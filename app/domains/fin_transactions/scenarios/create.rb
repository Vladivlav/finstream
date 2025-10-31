require "dry-monads"
require "pry"

module FinTransactions
  module Scenarios
    class Create
      include Dry::Monads[:result]

      STRATEGIES = {
        deposit: Strategies::CreateDeposit,
        withdrawal: Strategies::CreateWithdrawal,
        transfer: Strategies::CreateTransfer,
        refund: Strategies::CreateRefund
      }

      def initialize(params)
        @params = params
      end

      def call
        return Failure(:missing_operation_type) if strategy_class.nil?

        strategy_class.call(params)
      end

      private

      attr_reader :params

      def strategy_class
        return if params[:operation_type].nil?

        STRATEGIES[params[:operation_type].to_sym]
      end
    end
  end
end
