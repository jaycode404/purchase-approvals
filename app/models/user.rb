class User < ApplicationRecord
  enum :role, { requester: "requester", manager: "manager", finance: "finance" }, validate: true

  has_many :purchase_requests, foreign_key: :requester_id, inverse_of: :requester, dependent: :restrict_with_error

  validates :name, presence: true
end
