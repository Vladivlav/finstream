class FinTransaction < ApplicationRecord
  has_many :entries, dependent: :destroy

  enum :operation_type, { deposit: 0, withdrawal: 1, transfer: 2, refund: 3 }
  enum :status, { pending: 0, completed: 1, failed: 2 }

  validates :operation_type, :amount, :currency, presence: true
  validates :amount, numericality: { greater_than: 0 }
end
