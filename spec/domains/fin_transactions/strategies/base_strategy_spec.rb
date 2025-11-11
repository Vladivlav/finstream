require "rails_helper"
require "dry-monads"

module FinTransactions
  describe Strategies::BaseStrategy do
    include Dry::Monads[:result]

    it "forbids to initialize abstract class" do
      expect { described_class.new(create_entries: nil) }.to raise_error(NotImplementedError)
    end

    context "with stubbed initialization" do
      subject(:strategy) { strategy_class.new(create_entries: create_entries) }

      let(:strategy_class) do
        Class.new(described_class) do
          def initialize(create_entries:)
            super(create_entries: create_entries)
          end
        end
      end
      let(:entry) { build :entry }
      let(:create_entries) { class_double("Entries::Commands::CreateForDeposit", call: Success([ entry ])) }
      let(:valid_params) do
        {
          operation_type: :deposit,
          status: :pending,
          amount: 10.00,
          currency: "USD",
          external_id: "tx_123",
          source_service: "billing",
          source_account_id: 1,
          destination_account_id: 2,
          processed_at: Time.current
        }
      end

      before do
        allow(FinTransaction).to receive(:create!).and_call_original
      end

      xit "runs in transaction" do
        allow(ActiveRecord::Base).to receive(:transaction).and_call_original
        strategy.call(valid_params)
        expect(ActiveRecord::Base).to have_received(:transaction)
      end

      it "creates a finnancial transaction" do
      end

      it "creates entries for the created fin_transaction" do
      end

      describe "returned result" do
        it "is a Success monad" do
        end

        it "contains created fin_transaction" do
        end

        specify "returned transaction contains created entries" do
        end
      end

      context "when fin_transaction creation fails" do
        it "returns a Failure monad" do
        end

        it "raises an error" do
        end

        it "does not attempt to create entries" do
        end
      end

      context "when entries creation fails" do
        it "returns a Failure monad" do
        end

        it "does not persist the fin_transaction" do
        end
      end
    end
  end
end
