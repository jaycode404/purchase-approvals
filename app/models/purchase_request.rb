class PurchaseRequest < ApplicationRecord
  AMOUNT_FORMAT = /\A\d{1,7}(\.\d{1,2})?\z/

  belongs_to :requester, class_name: "User", inverse_of: :purchase_requests
  has_many :audit_events, -> { order(:id) }, inverse_of: :purchase_request, dependent: :restrict_with_error

  enum :status, {
    pending_manager: "pending_manager",
    pending_finance: "pending_finance",
    approved: "approved",
    rejected: "rejected"
  }, validate: true

  # What was approved must stay what was requested.
  attr_readonly :requester_id, :vendor, :description, :justification, :amount_cents

  validates :vendor, :description, presence: true, length: { maximum: 120 }
  validates :justification, presence: true, length: { maximum: 1_000 }
  validate :amount_is_valid

  scope :newest_first, -> { order(id: :desc) }
  scope :visible_to, ->(user) { user.requester? ? where(requester: user) : all }

  attr_reader :amount

  # Takes what a person types ("1,250.50") and stores integer cents.
  def amount=(value)
    @amount = value.to_s.delete(", $")
    self.amount_cents = (BigDecimal(@amount) * 100).to_i if @amount.match?(AMOUNT_FORMAT)
  end

  def pending?
    pending_manager? || pending_finance?
  end

  def decidable_by?(user)
    ApprovalPolicy.blocking_reason(request: self, user: user).nil?
  end

  private

  def amount_is_valid
    return if amount_cents.to_i.positive?

    errors.add(:amount, "must be a positive number with up to two decimals")
  end
end
