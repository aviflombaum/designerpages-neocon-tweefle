require 'test_helper'

class TweetImageTest < ActiveSupport::TestCase
  # Replace this with your real tests.
  test "the truth" do
    assert true
  end
end

# == Schema Info
# Schema version: 20090624034849
#
# Table name: tweet_images
#
#  id           :integer(4)      not null, primary key
#  parent_id    :integer(4)
#  tweet_id     :integer(4)
#  content_type :string(255)
#  filename     :string(255)
#  height       :integer(4)
#  size         :integer(4)
#  thumbnail    :string(255)
#  width        :integer(4)
#  created_at   :datetime
#  updated_at   :datetime