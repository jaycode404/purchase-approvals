require "test_helper"

class ApprovalPolicyTest < ActiveSupport::TestCase
  test "the limit itself only needs a manager" do
    assert_equal "approved", after_manager(1_000_00)
  end

  test "one cent above the limit also needs finance" do
    assert_equal "pending_finance", after_manager(1_000_01)
  end

  test "finance approval is final" do
    assert_equal "approved", ApprovalPolicy.status_after_approval(status: "pending_finance", amount_cents: 9_000_00)
  end

  private

  def after_manager(cents)
    ApprovalPolicy.status_after_approval(status: "pending_manager", amount_cents: cents)
  end
end
