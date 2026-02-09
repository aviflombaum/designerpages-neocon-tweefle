require 'test_helper'

class SettingTest < ActiveSupport::TestCase
  # Replace this with your real tests.
  test "the truth" do
    assert true
  end
end

# == Schema Info
# Schema version: 20090624034849
#
# Table name: settings
#
#  id         :integer(4)      not null, primary key
#  name       :string(255)
#  values     :text
#  created_at :datetime
#  updated_at :datetime