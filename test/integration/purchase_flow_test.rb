require "test_helper"

class PurchaseFlowTest < ActionDispatch::IntegrationTest
  test "a large purchase goes from request to final approval" do
    act_as users(:ana)
    post purchase_requests_path, params: {
      purchase_request: { vendor: "Acme", description: "Laptops", amount: "4,000.00", justification: "New hires" }
    }
    request = PurchaseRequest.last
    assert_redirected_to request
    assert_equal users(:ana), request.requester

    [users(:maya), users(:lucy)].each do |approver|
      act_as approver
      post purchase_request_decision_path(request), params: { decision: "approve", comment: "OK" }
    end

    assert request.reload.approved?
    get purchase_request_path(request)
    assert_select ".timeline li", 3
  end

  test "an invalid request is shown again with errors" do
    act_as users(:ana)
    post purchase_requests_path, params: {
      purchase_request: { vendor: "", description: "Laptops", amount: "free", justification: "Why not" }
    }
    assert_response :unprocessable_entity
    assert_select "[role=alert] li", 2
  end

  test "status and requester cannot be set from the form" do
    act_as users(:ana)
    post purchase_requests_path, params: {
      purchase_request: { vendor: "Acme", description: "Mouse", amount: "10", justification: "Broken",
                          status: "approved", requester_id: users(:ben).id }
    }
    assert PurchaseRequest.last.pending_manager?
    assert_equal users(:ana), PurchaseRequest.last.requester
  end

  test "requesters only see their own requests, in HTML and in JSON" do
    own = submit_request(requester: users(:ana))
    other = submit_request(requester: users(:ben))
    act_as users(:ana)

    get api_purchase_requests_path
    assert_equal [own.id], response.parsed_body["purchase_requests"].pluck("id")

    get purchase_request_path(other)
    assert_response :not_found
  end

  test "the JSON endpoint says what the current user can decide" do
    request = submit_request
    act_as users(:maya)
    get api_purchase_requests_path

    item = response.parsed_body["purchase_requests"].sole
    assert_equal request.id, item["id"]
    assert_equal 500_00, item["amount_cents"]
    assert_equal "pending_manager", item["status"]
    assert item["can_decide"]
  end
end
