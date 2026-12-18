require "test_helper"

class DecidePurchaseRequestTest < ActiveSupport::TestCase
  test "a manager alone approves up to the limit" do
    request = submit_request(amount: "1000.00")

    assert decide(request, users(:maya)).success?
    assert request.approved?
  end

  test "above the limit goes to the manager and then to finance" do
    request = submit_request(amount: "1000.01")

    assert_not decide(request, users(:lucy)).success?, "finance cannot go first"
    assert decide(request, users(:maya)).success?
    assert request.pending_finance?
    assert_not decide(request, users(:omar)).success?, "a manager cannot do the finance step"
    assert decide(request, users(:lucy)).success?
    assert request.approved?
  end

  test "a rejection ends the process" do
    request = submit_request(amount: "5000")

    assert decide(request, users(:maya), "reject").success?
    assert request.rejected?
    assert_equal "This request is already rejected.", decide(request, users(:lucy)).error
  end

  test "nobody decides on their own request, whatever their role" do
    own_manager_request = submit_request(requester: users(:maya))
    assert_equal "You cannot decide on your own request.", decide(own_manager_request, users(:maya)).error
    assert_equal "You cannot decide on your own request.", decide(own_manager_request, users(:maya), "reject").error
    assert decide(own_manager_request, users(:omar)).success?

    own_finance_request = submit_request(requester: users(:lucy), amount: "5000")
    assert decide(own_finance_request, users(:maya)).success?
    assert_equal "You cannot decide on your own request.", decide(own_finance_request, users(:lucy)).error
    assert decide(own_finance_request, users(:paul)).success?
  end

  test "requesters cannot decide" do
    assert_not decide(submit_request, users(:ben)).success?
  end

  test "records who did what, when and why" do
    request = submit_request(amount: "5000")
    decide(request, users(:maya), comment: "Budgeted")
    decide(request, users(:lucy), "reject", comment: "Too expensive")

    history = request.audit_events.reload.map { |e| [e.actor.name, e.action, e.from_status, e.to_status, e.comment] }
    assert_equal [
      ["Ana", "submitted", nil, "pending_manager", nil],
      ["Maya", "approved", "pending_manager", "pending_finance", "Budgeted"],
      ["Lucy", "rejected", "pending_finance", "rejected", "Too expensive"]
    ], history
    assert request.audit_events.all?(&:created_at)
  end

  test "a refused decision changes nothing" do
    request = submit_request

    assert_no_difference -> { AuditEvent.count } do
      assert_not decide(request, users(:maya), comment: "  ").success?
      assert_not decide(request, users(:maya), "delete").success?
      assert_not decide(request, users(:lucy)).success?
    end
    assert request.reload.pending_manager?
  end
end
