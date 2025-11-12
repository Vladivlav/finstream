namespace :data_migration do
  desc "Create partitioned entries table and migrate data"
  task partition_entries: :environment do
    # 1. Create new partitioned table
    ActiveRecord::Base.connection.execute <<~SQL
      CREATE TABLE IF NOT EXISTS entries_partitioned (
        id BIGINT NOT NULL,
        entry_type INTEGER NOT NULL,
        fin_transaction_id BIGINT NOT NULL,
        account_id UUID NOT NULL,
        amount NUMERIC NOT NULL,
        currency VARCHAR NOT NULL,
        posted_at TIMESTAMP,
        created_at TIMESTAMP NOT NULL,
        updated_at TIMESTAMP NOT NULL,
        PRIMARY KEY (fin_transaction_id, id)
      ) PARTITION BY HASH (fin_transaction_id);
    SQL

    # 1.1 Create FK for entries_partitioned on fin_transaction_id
    ActiveRecord::Base.connection.execute <<~SQL
      ALTER TABLE entries_partitioned
      ADD CONSTRAINT fk_entries_partitioned_fin_transactions
      FOREIGN KEY (fin_transaction_id)
      REFERENCES fin_transactions(id);
    SQL

    # 2. Create partitions and indexes
    (0..3).each do |i|
      ActiveRecord::Base.connection.execute <<~SQL
        CREATE TABLE IF NOT EXISTS entries_p#{i}
        PARTITION OF entries_partitioned
        FOR VALUES WITH (MODULUS 4, REMAINDER #{i});
      SQL

      ActiveRecord::Base.connection.execute <<~SQL
        CREATE INDEX IF NOT EXISTS index_entries_p#{i}_on_entry_type
        ON entries_p#{i} (entry_type);
      SQL

      ActiveRecord::Base.connection.execute <<~SQL
        CREATE INDEX IF NOT EXISTS index_entries_p#{i}_on_fin_transaction_id
        ON entries_p#{i} (fin_transaction_id);
      SQL

      ActiveRecord::Base.connection.execute <<~SQL
        CREATE INDEX IF NOT EXISTS index_entries_p#{i}_on_posted_at
        ON entries_p#{i} (posted_at);
      SQL
    end

    # 3. Create temp model for new table to insert records
    class EntriesPartitioned < ApplicationRecord
      self.table_name = "entries_partitioned"
    end

    # 4. Insert records into new table with batches
    batch_size = ENV.fetch("BATCH_SIZE", 20_000).to_i

    unless ENV["DRY_RUN"] == "true"
      Entry.find_in_batches(batch_size: batch_size) do |batch|
        puts "Starting batch from id=#{batch.first.id} to id=#{batch.last.id}"
        EntriesPartitioned.insert_all(batch.map(&:attributes))
        puts "Finished batch up to id=#{batch.last.id}"
      end
    end

    # 5. Rename tables
    ActiveRecord::Base.connection.execute "ALTER TABLE entries RENAME TO entries_old;"
    ActiveRecord::Base.connection.execute "ALTER TABLE entries_partitioned RENAME TO entries;"
  end
end
