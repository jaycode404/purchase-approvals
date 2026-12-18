class DecisionsController < ApplicationController
  def create
    purchase_request = PurchaseRequest.visible_to(current_user).find(params[:purchase_request_id])
    result = DecidePurchaseRequest.call(
      request: purchase_request,
      actor: current_user,
      decision: params[:decision],
      comment: params[:comment]
    )

    if result.success?
      redirect_to purchase_request, notice: "Decision recorded."
    else
      redirect_to purchase_request, alert: result.error
    end
  end
end
