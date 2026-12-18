require "test_helper"

class PurchaseRequestTest < ActiveSupport::TestCase
  test "stores typed amounts as integer cents" do
    assert_equal 1_250_50, PurchaseRequest.new(amount: "1,250.50").amount_cents
    assert_equal 19_99, PurchaseRequest.new(amount: "19.99").amount_cents
  end

  test "rejects amounts that are not positive money" do
    ["", "0", "-5", "abc", "1.999", "NaN", "1e9"].each do |value|
      request = submit_request(amount: value)
      assert_not request.persisted?, "#{value.inspect} should be invalid"
      assert request.errors[:amount].any?
    end
  end

  test "the amount cannot change after submission" do
    request = submit_request
    assert_raises(ActiveRecord::ReadonlyAttributeError) { request.update!(amount: "1.00") }
  end
end
