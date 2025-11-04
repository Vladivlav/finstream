module FinTransactions
  module Strategies
    class CreateWithdrawal < BaseStrategy
      def initialize(create_entries: Entries::Commands::CreateForWithdrawal)
        super(create_entries: create_entries)
      end

      def call(params)
        return Failure(:invalid_operation_type) if params[:operation_type] != :withdrawal

        super(params)
      end
    end
  end
end
