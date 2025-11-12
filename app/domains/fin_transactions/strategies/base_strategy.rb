module FinTransactions
  module Strategies
    class BaseStrategy
      include Dry::Monads[:result]
      include Dry::Monads::Do.for(:call)

      def initialize(create_entries:)
        raise NotImplementedError, "#{self.class} is abstract and cannot be instantiated" if self.class == BaseStrategy

        @create_entries = create_entries
      end

      def self.call(params)
        new.call(params)
      end

      def call(params)
        ActiveRecord::Base.transaction do
          fin_transaction = FinTransaction.create!(params)
          entries         = yield create_entries.call(fin_transaction)

          fin_transaction.entries << entries
          Success(fin_transaction)
        end
      rescue ActiveRecord::RecordInvalid => e
        Failure(e)
      end

      private

      attr_reader :create_entries
    end
  end
end
