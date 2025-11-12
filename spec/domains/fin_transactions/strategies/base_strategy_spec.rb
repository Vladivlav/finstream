require "rails_helper"

describe FinTransactions::Strategies::BaseStrategy do
  it "forbids to initialize abstract class" do
    expect { described_class.new(create_entries: nil) }.to raise_error(NotImplementedError)
  end
end
