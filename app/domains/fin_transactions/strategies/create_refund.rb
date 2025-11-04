module FinTransactions
  module Strategies
    class CreateRefund < BaseStrategy
      def initialize(create_entries: Entries::Commands::CreateForRefund)
        super(create_entries: create_entries)
      end

      def call(params)
        return Failure(:invalid_operation_type) if params[:operation_type] != :refund

        super(params)
      end
    end
  end
end
