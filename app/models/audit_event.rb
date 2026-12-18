# Append-only: an event can be created but never changed or removed.
class AuditEvent < ApplicationRecord
  belongs_to :purchase_request, inverse_of: :audit_events
  belongs_to :actor, class_name: "User"

  enum :action, { submitted: "submitted", approved: "approved", rejected: "rejected" }, validate: true

  def readonly?
    persisted?
  end

  def delete
    raise ActiveRecord::ReadOnlyRecord, "Audit events cannot be deleted"
  end
end
