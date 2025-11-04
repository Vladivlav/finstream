# spec/factories/fin_transactions.rb
FactoryBot.define do
  factory :fin_transaction do
    operation_type         { :deposit }
    status                 { :pending }
    amount                 { 100.00 }
    currency               { "USD" }
    external_id            { "ext-#{SecureRandom.hex(4)}" }
    source_service         { "billing" }
    source_account_id      { SecureRandom.uuid }
    destination_account_id { SecureRandom.uuid }

    processed_at           { nil }

    trait :processed do
      status       { :processed }
      processed_at { Time.current }
    end

    trait :transfer do
      operation_type { :transfer }
    end
  end
end
