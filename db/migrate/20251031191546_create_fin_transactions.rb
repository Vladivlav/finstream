class CreateFinTransactions < ActiveRecord::Migration[7.1]
  def change
    create_table :fin_transactions do |t|
      # ENUMS
      t.integer :operation_type, null: false
      t.integer :status, default: 0, null: false

      t.decimal :amount, precision: 12, scale: 2, null: false
      t.string  :currency, null: false
      t.string  :external_id
      t.string  :source_service

      t.uuid :source_account_id, comment: "UUID of the source account from external service"
      t.uuid :destination_account_id, comment: "UUID of the destination account from external service"

      t.datetime :processed_at
      t.timestamps
    end

    add_index :fin_transactions, :operation_type
    add_index :fin_transactions, :external_id
    add_index :fin_transactions, :processed_at
  end
end
