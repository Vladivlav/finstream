class CreateEntries < ActiveRecord::Migration[7.1]
  def change
    create_table :entries do |t|
      # ENUMS
      t.integer :entry_type, null: false, comment: "debit or credit"

      t.references :fin_transaction, null: false, foreign_key: true
      t.uuid       :account_id, null: false, comment: "Account's UUID from external service"
      t.decimal    :amount, precision: 12, scale: 2, null: false
      t.string     :currency, null: false
      t.datetime   :posted_at
      t.timestamps
    end

    add_index :entries, :entry_type
    add_index :entries, :posted_at
  end
end
