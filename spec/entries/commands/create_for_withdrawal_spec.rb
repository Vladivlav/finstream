require 'rails_helper'

RSpec.describe Entries::Commands::CreateForWithdrawal do
  describe '.call' do
    let(:fin_transaction) { create(:fin_transaction, operation_type: :withdrawal) }

    subject(:result) { described_class.call(fin_transaction) }

    context 'when creation succeeds' do
      it 'wraps creation in a transaction' do
        expect(ActiveRecord::Base).to receive(:transaction).and_call_original
        result
      end

      it 'creates two entries in the database' do
        expect { result }.to change(Entry, :count).by(2)
      end

      it 'creates a debit entry with correct attributes' do
        result
        debit = Entry.find_by(entry_type: :debit)
        expect(debit).to have_attributes(
          fin_transaction_id: fin_transaction.id,
          account_id: fin_transaction.destination_account_id,
          amount: fin_transaction.amount,
          currency: fin_transaction.currency
        )
      end

      it 'creates a credit entry with correct attributes' do
        result
        credit = Entry.find_by(entry_type: :credit)
        expect(credit).to have_attributes(
          fin_transaction_id: fin_transaction.id,
          account_id: "2e6f51ae-26e9-4208-a501-4d18d3a751f4",
          amount: fin_transaction.amount,
          currency: fin_transaction.currency
        )
      end

      it 'returns Success with both entries' do
        expect(result).to be_success
        expect(result.value!).to all(be_a(Entry))
        expect(result.value!.map(&:entry_type)).to contain_exactly('debit', 'credit')
      end
    end

    context 'when second entry fails to create' do
      before do
        allow(Entry).to receive(:create!).and_wrap_original do |method, *args|
          if args.first[:entry_type] == :credit
            raise ActiveRecord::RecordInvalid.new(Entry.new)
          else
            method.call(*args)
          end
        end
      end

      it 'does not persist any entries' do
        expect { result rescue nil }.not_to change(Entry, :count)
      end

      it 'returns Failure with the error' do
        expect(result).to be_failure
        expect(result.failure).to be_a(ActiveRecord::RecordInvalid)
      end
    end
  end
end
