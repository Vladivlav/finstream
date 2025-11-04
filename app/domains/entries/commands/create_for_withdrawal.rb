module Entries
  module Commands
    class CreateForDeposit
      include Dry::Monads[:result]

      def initialize(params)
        @params = params
      end

      def call
      end

      private

      attr_reader :params
    end
  end
end
