require "test_helper"

# Uses real threads and real commits, so it cannot run inside the usual test transaction.
class ConcurrentDecisionTest < ActiveSupport::TestCase
  self.use_transactional_tests = false

  teardown do
    AuditEvent.delete_all
    PurchaseRequest.delete_all
  end

  test "two managers approving at once produce one approval" do
    request = submit_request
    results = decide_at_once(request, users(:maya), users(:omar))

    assert_equal 1, results.count(&:success?)
    assert_includes results.map(&:error), "This request is already approved."
    assert_equal 1, request.audit_events.approved.count
    assert request.reload.approved?
  end

  test "a double click by one manager does not skip finance" do
    request = submit_request(amount: "5000")
    results = decide_at_once(request, users(:maya), users(:maya))

    assert_equal 1, results.count(&:success?)
    assert_equal 1, request.audit_events.approved.count
    assert request.reload.pending_finance?
  end

  private

  # Both threads load the request while it is still pending, then go together.
  def decide_at_once(request, *actors)
    loaded = Queue.new
    start = Queue.new

    threads = actors.map do |actor|
      Thread.new do
        ActiveRecord::Base.connection_pool.with_connection do
          copy = PurchaseRequest.find(request.id)
          loaded << true
          start.pop
          decide(copy, actor)
        end
      end
    end

    actors.size.times { loaded.pop }
    actors.size.times { start << true }
    threads.map(&:value)
  end
end
