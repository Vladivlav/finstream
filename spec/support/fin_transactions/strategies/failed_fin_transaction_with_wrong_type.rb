require "rails_helper"

RSpec.shared_examples "failed fin_transaction creation with wrong operation type" do
  subject(:strategy) { described_class.new }

  it "returns a Failure monad" do
    expect(strategy.call(invalid_params)).to be_a_failure
  end
end
