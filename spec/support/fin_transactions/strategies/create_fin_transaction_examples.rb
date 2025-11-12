require "rails_helper"
require "dry-monads"

RSpec.shared_examples "create fin_transaction" do
  subject(:strategy) { described_class.new(create_entries: create_entries) }

  include Dry::Monads[:result]

  let(:fin_transaction) { build :fin_transaction }
  let(:entry)           { build :entry }

  before do
    allow(FinTransaction).to receive(:create!).with(valid_params).and_return(fin_transaction)
  end

  it "runs in transaction" do
    allow(ActiveRecord::Base).to receive(:transaction).and_call_original
    strategy.call(valid_params)
    expect(ActiveRecord::Base).to have_received(:transaction)
  end

  it "creates a finnancial transaction" do
    strategy.call(valid_params)
    expect(FinTransaction).to have_received(:create!).with(valid_params)
  end

  it "creates entries for the created fin_transaction" do
    strategy.call(valid_params)
    expect(create_entries).to have_received(:call).with(fin_transaction)
  end

  describe "returned result" do
    it "is a Success monad" do
      expect(strategy.call(valid_params)).to be_a_success
    end

    it "contains created fin_transaction" do
      expect(strategy.call(valid_params).value!).to eq fin_transaction
    end

    specify "returned transaction contains created entries" do
      result = strategy.call(valid_params).value!
      expect(result.entries).to eq [ entry ]
    end
  end

  context "when fin_transaction creation fails" do
    before do
      allow(FinTransaction).to receive(:create!).and_raise(ActiveRecord::RecordInvalid)
    end

    it "returns a Failure monad" do
      expect(strategy.call(valid_params)).to be_a_failure
    end

    it "does not attempt to create entries" do
      expect(create_entries).not_to receive(:call)
    end
  end

  context "when entries creation fails" do
    before do
      allow(create_entries).to receive(:call).and_return(Failure(:creation_failed))
    end

    it "returns a Failure monad" do
      expect(strategy.call(valid_params)).to be_a_failure
    end

    it "does not persist the fin_transaction" do
      expect { strategy.call(valid_params) }.not_to change(FinTransaction, :count)
    end
  end
end
