ENV["RAILS_ENV"] ||= "test"
require_relative "../config/environment"
require "rails/test_help"

module PurchaseTestHelper
  def submit_request(requester: users(:ana), amount: "500.00", **overrides)
    SubmitPurchaseRequest.call(
      requester: requester,
      attributes: { vendor: "Acme", description: "Monitors", justification: "Needed", amount: amount, **overrides }
    )
  end

  def decide(request, actor, decision = "approve", comment: "Looks right")
    DecidePurchaseRequest.call(request: request, actor: actor, decision: decision, comment: comment)
  end
end

module ActiveSupport
  class TestCase
    include PurchaseTestHelper

    fixtures :all
  end
end

class ActionDispatch::IntegrationTest
  def act_as(user)
    post demo_session_path, params: { user_id: user.id }
  end
end
