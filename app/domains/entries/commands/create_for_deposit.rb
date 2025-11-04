module Entries
  module Commands
    class CreateForDeposit
      include Dry::Monads[:result]

      def initialize(params)
        @params = params
      end

      def self.call(fin_transaction)
        new(fin_transaction).call
      end

      def call(fin_transaction)
      end

      private

      attr_reader :params
    end
  end
end
