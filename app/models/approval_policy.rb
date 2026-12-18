# The amount rule, in one place. No database, no HTTP: easy to read and to test.
class ApprovalPolicy
  MANAGER_LIMIT_CENTS = 1_000_00 # $1,000.00

  ROLE_FOR_STATUS = { "pending_manager" => "manager", "pending_finance" => "finance" }.freeze

  def self.finance_required?(amount_cents)
    amount_cents > MANAGER_LIMIT_CENTS
  end

  def self.status_after_approval(status:, amount_cents:)
    return "pending_finance" if status == "pending_manager" && finance_required?(amount_cents)

    "approved"
  end

  # Returns nil when the user may decide, or the reason why not.
  def self.blocking_reason(request:, user:)
    role_needed = ROLE_FOR_STATUS[request.status]

    if role_needed.nil?
      "This request is already #{request.status}."
    elsif request.requester_id == user.id
      "You cannot decide on your own request."
    elsif user.role != role_needed
      "This step needs someone from #{role_needed}."
    end
  end
end
