# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.0].define(version: 2025_10_31_191554) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "entries", force: :cascade do |t|
    t.integer "entry_type", null: false, comment: "debit or credit"
    t.bigint "fin_transaction_id", null: false
    t.uuid "account_id", null: false, comment: "Account's UUID from external service"
    t.decimal "amount", precision: 12, scale: 2, null: false
    t.string "currency", null: false
    t.datetime "posted_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["entry_type"], name: "index_entries_on_entry_type"
    t.index ["fin_transaction_id"], name: "index_entries_on_fin_transaction_id"
    t.index ["posted_at"], name: "index_entries_on_posted_at"
  end

  create_table "fin_transactions", force: :cascade do |t|
    t.integer "operation_type", null: false
    t.integer "status", default: 0, null: false
    t.decimal "amount", precision: 12, scale: 2, null: false
    t.string "currency", null: false
    t.string "external_id"
    t.string "source_service"
    t.uuid "source_account_id", comment: "UUID of the source account from external service"
    t.uuid "destination_account_id", comment: "UUID of the destination account from external service"
    t.datetime "processed_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["external_id"], name: "index_fin_transactions_on_external_id"
    t.index ["operation_type"], name: "index_fin_transactions_on_operation_type"
    t.index ["processed_at"], name: "index_fin_transactions_on_processed_at"
  end

  add_foreign_key "entries", "fin_transactions"
end
