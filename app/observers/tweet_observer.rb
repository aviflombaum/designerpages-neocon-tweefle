class TweetObserver < ActiveRecord::Observer
  def before_save(tweet)
    if tweet.status_changed? && tweet.expedite?
      tweet.expedited_at = Time.now.utc
    end
  end
  
  def after_save(tweet)
    # Keeping Count of Statuses For User
    Person.update_tweet_counts(tweet)
  end
end