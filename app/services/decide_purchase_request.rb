# Approves or rejects one step of a purchase request.
#
# Everything that matters happens inside `with_lock`, which opens a transaction,
# locks the row and reloads it. If two people click "Approve" at the same time,
# the second one waits, then sees the status the first one left behind, and the
# rules below are checked against that fresh status.
class DecidePurchaseRequest
  Result = Data.define(:error) do
    def success? = error.nil?
  end

  DECISIONS = %w[approve reject].freeze

  def self.call(...) = new(...).call

  def initialize(request:, actor:, decision:, comment:)
    @request = request
    @actor = actor
    @decision = decision.to_s
    @comment = comment.to_s.strip
  end

  def call
    return Result.new("Choose approve or reject.") unless DECISIONS.include?(@decision)
    return Result.new("Please add a comment.") if @comment.empty?

    @request.with_lock do
      error = ApprovalPolicy.blocking_reason(request: @request, user: @actor)
      record_decision unless error
      Result.new(error)
    end
  end

  private

  def record_decision
    from_status = @request.status

    @request.update!(status: next_status)
    @request.audit_events.create!(
      actor: @actor,
      action: @decision == "approve" ? :approved : :rejected,
      from_status: from_status,
      to_status: @request.status,
      comment: @comment
    )
  end

  def next_status
    return "rejected" if @decision == "reject"

    ApprovalPolicy.status_after_approval(status: @request.status, amount_cents: @request.amount_cents)
  end
end
