require 'ruby-progressbar'
require 'parallel'

module Generator
  class BulkFinData
    def self.call(total_count, batch_size)
      new.call(total_count, batch_size)
    end

    def call(total_count, batch_size)
      raise "batch_size must be <= 5000" if batch_size > 5000

      started_at = Time.now

      progress = ProgressBar.create(
        total: total_count,
        format: "%t: |%B| %c/%C (%p%)",
        throttle_rate: 0.05
      )

      system_id = :"2e6f51ae-26e9-4208-a501-4d18d3a751f4"
      deposit_type = FinTransaction.operation_types[:deposit]
      pending_status = FinTransaction.statuses[:pending]
      entry_debit_type = Entry.entry_types[:debit]
      entry_credit_type = Entry.entry_types[:credit]

      last_id = FinTransaction.last.id.to_i
      id_mutex = Mutex.new

      chunks = (total_count.to_f / batch_size).ceil
      Parallel.each(1..chunks, in_threads: 8) do |_|
        fin_txns = []
        entries = []

        batch_size.times do
          now = Time.current
          amount = rand(10.0..1000.0).round(2)
          client_id = SecureRandom.uuid
          currency = :"USD"

          txn_id = nil
          id_mutex.synchronize do
            last_id += 1
            txn_id = last_id
          end

          fin_txns << {
            id: txn_id,
            operation_type: deposit_type,
            status: pending_status,
            amount: amount,
            currency: currency,
            external_id: "ext-#{SecureRandom.hex(4)}",
            source_service: :"bulk_seed",
            source_account_id: SecureRandom.uuid,
            destination_account_id: client_id,
            created_at: now,
            updated_at: now
          }

          entries << {
            entry_type: entry_debit_type,
            fin_transaction_id: txn_id,
            account_id: system_id,
            amount: amount,
            currency: currency,
            posted_at: now,
            created_at: now,
            updated_at: now
          }

          entries << {
            entry_type: entry_credit_type,
            fin_transaction_id: txn_id,
            account_id: client_id,
            amount: amount,
            currency: currency,
            posted_at: now,
            created_at: now,
            updated_at: now
          }

          progress.increment
        end

        ActiveRecord::Base.connection_pool.with_connection do
          FinTransaction.insert_all(fin_txns)
          Entry.insert_all(entries)
        end
      end

      duration = Time.now - started_at
      txn_per_sec = (total_count / duration).round(2)
      entry_per_sec = (total_count * 2 / duration).round(2)

      puts "\n⏱ Время выполнения: #{duration.round(2)} секунд"
      puts "📈 Скорость: #{txn_per_sec} транзакций/сек, #{entry_per_sec} проводок/сек"
      puts "✅ Всего создано #{total_count} транзакций и #{total_count * 2} проводок"
    end
  end
end
