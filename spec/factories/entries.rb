# spec/factories/entries.rb
FactoryBot.define do
  factory :entry do
    fin_transaction

    entry_type { :credit }
    account_id { SecureRandom.uuid }
    amount     { 100.00 }
    currency   { "USD" }
    posted_at  { Time.current }
  end
end
