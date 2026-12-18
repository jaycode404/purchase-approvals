module Api
  class PurchaseRequestsController < ApplicationController
    def index
      requests = PurchaseRequest.visible_to(current_user).includes(:requester).newest_first

      render json: { purchase_requests: requests.map { |request| serialize(request) } }
    end

    private

    def serialize(request)
      {
        id: request.id,
        vendor: request.vendor,
        description: request.description,
        amount_cents: request.amount_cents,
        status: request.status,
        requester: request.requester.name,
        can_decide: request.decidable_by?(current_user),
        created_at: request.created_at.iso8601
      }
    end
  end
end
