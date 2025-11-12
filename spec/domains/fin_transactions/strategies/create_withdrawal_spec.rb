require "rails_helper"

RSpec.describe FinTransactions::Strategies::CreateWithdrawal do
  context "when handling successful creation" do
    include_examples "create fin_transaction" do
      let(:valid_params) { { amount: 100.0, currency: "USD", operation_type: :withdrawal } }
      let(:create_entries) { class_double("Entries::Commands::CreateForWithdrawal", call: Success([ entry ])) }
    end
  end

  context "when handling wrong operation type" do
    include_examples "failed fin_transaction creation with wrong operation type" do
      let(:invalid_params) { { amount: 100.0, currency: "USD", operation_type: :deposit } }
    end
  end
end
