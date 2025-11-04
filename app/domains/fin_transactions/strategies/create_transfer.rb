module FinTransactions
  module Strategies
    class CreateTransfer < BaseStrategy
      def initialize(create_entries: Entries::Commands::CreateForTransfer)
        super(create_entries: create_entries)
      end

      def call(params)
        return Failure(:invalid_operation_type) if params[:operation_type] != :transfer

        super(params)
      end
    end
  end
end
