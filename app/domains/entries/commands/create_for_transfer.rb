module Entries
  module Commands
    class CreateForTransfer
      include Dry::Monads[:result]

      def self.call(fin_transaction)
        new.call(fin_transaction)
      end

      def call(fin_transaction)
        entries = []
        ActiveRecord::Base.transaction do
          entries << Entry.create!(
            entry_type: :debit,
            fin_transaction: fin_transaction,
            account_id: fin_transaction.source_account_id,
            amount: fin_transaction.amount,
            currency: fin_transaction.currency,
            posted_at: Time.current
          )

          entries << Entry.create!(
            entry_type: :credit,
            fin_transaction: fin_transaction,
            account_id: fin_transaction.destination_account_id,
            amount: fin_transaction.amount,
            currency: fin_transaction.currency,
            posted_at: Time.current
          )
        end

        Success(entries)
      rescue => e
        Failure(e)
      end
    end
  end
end
