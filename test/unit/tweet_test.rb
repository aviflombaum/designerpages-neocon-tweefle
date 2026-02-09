require 'test_helper'

class TweetTest < ActiveSupport::TestCase
  # Replace this with your real tests.
  test "the truth" do
    assert true
  end
end

# == Schema Info
# Schema version: 20090624034849
#
# Table name: tweets
#
#  id                                  :integer(4)      not null, primary key
#  from_person_id                      :integer(4)
#  from_twitter_user_id                :integer(4)
#  moderator_id                        :integer(4)
#  sponsor_id                          :integer(4)
#  to_person_id                        :integer(4)
#  to_twitter_user_id                  :integer(4)
#  treatment_id                        :integer(4)
#  twitter_tweet_id                    :integer(8)      not null
#  avatar                              :string(255)     not null, default("default")
#  destination_urls                    :text
#  from_twitter_user_name              :string(255)
#  from_twitter_user_profile_image_url :text
#  inline_image_urls                   :text
#  iso_language_code                   :string(255)
#  processed_tweet_text                :text
#  raw_tweet_text                      :text
#  status                              :integer(4)      not null, default(0)
#  to_twitter_user_name                :string(255)
#  twitter_deleted                     :boolean(1)
#  twitter_tweet_html                  :text
#  urls                                :text
#  created_at                          :datetime
#  expedited_at                        :datetime
#  tweeted_at                          :datetime
#  updated_at                          :datetime