require 'test_helper'

class SponsorTest < ActiveSupport::TestCase
  # Replace this with your real tests.
  test "the truth" do
    assert true
  end
end

# == Schema Info
# Schema version: 20090624034849
#
# Table name: sponsors
#
#  id                 :integer(4)      not null, primary key
#  avatar             :string(255)
#  name               :string(255)
#  treatment_ids      :string(255)
#  twitter_user_ids   :string(255)
#  twitter_user_names :string(255)
#  created_at         :datetime
#  updated_at         :datetime