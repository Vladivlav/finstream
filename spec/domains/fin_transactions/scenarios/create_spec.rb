require "rails_helper"
require "dry-monads"

module FinTransactions
  describe Scenarios::Create do
    include Dry::Monads[:result]

    subject(:call!) { described_class.new(params).call }
    let(:params)    { { operation_type: operation_type, amount: 100.0, currency: "USD" } }

    before do
      strategies = described_class::STRATEGIES
      strategies.each_value do |strategy|
        allow(strategy).to receive(:call).with(params).and_return(Success(:ok))
      end
    end

    shared_examples "strategy caller" do |operation_type|
      it "calls the corresponding strategy for #{operation_type}" do
        call!
        strategy_class = described_class::STRATEGIES[operation_type]
        expect(strategy_class).to have_received(:call).with(params)
      end

      it "returns Success from the strategy for #{operation_type}" do
        expect(call!).to be_a_success
      end
    end

    shared_examples "failure caller" do |error_symbol|
      it "returns a Failure with :#{error_symbol}" do
        result = call!
        expect(result).to be_a_failure
        expect(result.failure).to eq(error_symbol)
      end
    end

    context "when transaction is deposit" do
      let(:operation_type) { :deposit }

      it_behaves_like "strategy caller", :deposit
    end

    context "when transaction is withdrawal" do
      let(:operation_type) { :withdrawal }

      it_behaves_like "strategy caller", :withdrawal
    end

    context "when transaction is refund" do
      let(:operation_type) { :refund }

      it_behaves_like "strategy caller", :refund
    end

    context "when transaction is transfer" do
      let(:operation_type) { :transfer }

      it_behaves_like "strategy caller", :transfer
    end

    context "when opertaion type is undetected" do
      let(:operation_type) { :unknown }

      it_behaves_like "failure caller", :missing_operation_type
    end

    context "when operation is nil" do
      let(:operation_type) { nil }

      it_behaves_like "failure caller", :missing_operation_type
    end

    context "when strategy returns Failure" do
      let(:operation_type) { :deposit }

      before do
        strategy_class = described_class::STRATEGIES[operation_type]
        allow(strategy_class).to receive(:call).with(params).and_return(Failure(:some_error_from_strategy))
      end

      it_behaves_like "failure caller", :some_error_from_strategy
    end
  end
end
