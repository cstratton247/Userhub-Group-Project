require "test_helper"

class AddressTest < ActiveSupport::TestCase
  test "street, city and state are required" do
    address = Address.new(user: users(:sara))
    assert_not address.valid?
    %i[street city state].each { |field| assert address.errors[field].any? }
  end
end
