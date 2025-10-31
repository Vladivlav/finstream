class Entry < ApplicationRecord
  belongs_to :fin_transaction

  enum :entry_type, { debit: 0, credit: 1 }

  validates :entry_type, :amount, :currency, presence: true
  validates :amount, numericality: true
end
