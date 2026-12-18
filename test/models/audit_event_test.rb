require "test_helper"

class AuditEventTest < ActiveSupport::TestCase
  setup { @event = submit_request.audit_events.first }

  test "cannot be edited" do
    assert_raises(ActiveRecord::ReadOnlyRecord) { @event.update!(comment: "changed") }
    assert_raises(ActiveRecord::ActiveRecordError) { @event.update_columns(comment: "changed") }
    assert_nil @event.reload.comment
  end

  test "cannot be removed" do
    assert_raises(ActiveRecord::ReadOnlyRecord) { @event.destroy }
    assert_raises(ActiveRecord::ReadOnlyRecord) { @event.delete }
    assert AuditEvent.exists?(@event.id)
  end
end
