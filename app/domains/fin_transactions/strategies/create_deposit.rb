module FinTransactions
  module Strategies
    class CreateDeposit < BaseStrategy
      def initialize(create_entries: Entries::Commands::CreateForDeposit)
        super(create_entries: create_entries)
      end

      def call(params)
        return Failure(:invalid_operation_type) if params[:operation_type] != :deposit

        super(params)
      end
    end
  end
end
