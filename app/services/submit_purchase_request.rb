# Saves the request and its first audit event together, or neither.
class SubmitPurchaseRequest
  def self.call(requester:, attributes:)
    request = PurchaseRequest.new(attributes)
    request.requester = requester

    PurchaseRequest.transaction do
      if request.save
        request.audit_events.create!(actor: requester, action: :submitted, to_status: request.status)
      end
    end

    request
  end
end
