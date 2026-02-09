require 'test_helper'

class PersonTest < ActiveSupport::TestCase
  # Replace this with your real tests.
  test "the truth" do
    assert true
  end
end

# == Schema Info
# Schema version: 20090624034849
#
# Table name: people
#
#  id                        :integer(4)      not null, primary key
#  twitter_user_id           :integer(4)
#  approved_tweets_count     :integer(4)      default(0)
#  followers_count           :integer(4)      default(0)
#  received_tweets_count     :integer(4)      default(0)
#  sent_tweets_count         :integer(4)      default(0)
#  signed_up_via_dp          :boolean(1)
#  spam_tweets_count         :integer(4)      default(0)
#  status                    :integer(4)      default(0)
#  twitter_profile_image_url :text
#  twitter_user_name         :string(255)
#  updates_count             :integer(4)      default(0)
#  created_at                :datetime
#  updated_at                :datetime