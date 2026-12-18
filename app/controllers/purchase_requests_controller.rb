class PurchaseRequestsController < ApplicationController
  def index
    requests = PurchaseRequest.visible_to(current_user).includes(:requester).newest_first
    @waiting_on_me, @others = requests.partition { |request| request.decidable_by?(current_user) }
  end

  def show
    @purchase_request = PurchaseRequest.visible_to(current_user).find(params[:id])
    @audit_events = @purchase_request.audit_events.includes(:actor)
  end

  def new
    @purchase_request = PurchaseRequest.new
  end

  def create
    @purchase_request = SubmitPurchaseRequest.call(requester: current_user, attributes: request_params)

    if @purchase_request.persisted?
      redirect_to @purchase_request, notice: "Request submitted."
    else
      render :new, status: :unprocessable_entity
    end
  end

  private

  def request_params
    params.expect(purchase_request: %i[vendor description amount justification])
  end
end
