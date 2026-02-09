require "fastercsv"

task :attitude_data => :environment do
  positive_ids = Tweet.positive_attitude.collect(&:id)
  negative_ids = Tweet.negative_attitude.collect(&:id)
  overlap = positive_ids & negative_ids
  positive_ids = positive_ids - negative_ids
  negative_ids = negative_ids + overlap
  positive_tweets = Tweet.find(:all, :conditions => {:id => positive_ids})
  negative_tweets = Tweet.find(:all, :conditions => {:id => negative_ids})
  negative_tweets_by_hour = negative_tweets.group_by{|t| t.tweeted_at.hour}
  positive_tweets_by_hour = positive_tweets.group_by{|t| t.tweeted_at.hour}
  (0..24).each do |i| 
    FasterCSV.open("#{RAILS_ROOT}/lib/tasks/attitude_data/positive_tweets_at_#{i}.csv", "w") do |csv|
      positive_tweets_by_hour[i].each do |t|
        csv << [t.id, t.from_twitter_user_name, t.to_twitter_user_name, t.twitter_tweet_id, t.raw_tweet_text, t.processed_tweet_text, t.tweeted_at]
      end if positive_tweets_by_hour[i]
    end
    FasterCSV.open("#{RAILS_ROOT}/lib/tasks/attitude_data/negative_tweets_at_#{i}.csv", "w") do |csv|
      negative_tweets_by_hour[i].each do |t|
        csv << [t.id, t.from_twitter_user_name, t.to_twitter_user_name, t.twitter_tweet_id, t.raw_tweet_text, t.processed_tweet_text, t.tweeted_at]
      end if negative_tweets_by_hour[i]
    end    
  end
end

      