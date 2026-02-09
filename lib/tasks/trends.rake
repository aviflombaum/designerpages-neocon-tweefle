namespace :trends do
  task :generate => :environment do
    age = ENV['age'].blank? ? 2.years : ENV['age'].to_i.hours
    trends = Tweet.trending_tweets(:age => age, :trend_hash => true)
    for trend in trends
      topic = trend.first.to_sym
      data = trend.last
      new_trend = Trend.new
      new_trend.topic = trend.first.to_sym
      new_trend.sidebar = data[:sidebar]
      new_trend.trending_word_count = data[:trending_word_count]
      new_trend.tweets = data[:tweets].map do |tweet_twitter_id, tweet_data|
       {
         tweet_twitter_id.to_s => {
           :score => tweet_data[:score],
           :processed_tweet_text => tweet_data[:tweet][:processed_tweet_text],
           :tweeted_at => tweet_data[:tweet][:tweeted_at],
           :from_twitter_user_name => tweet_data[:tweet][:from_twitter_user_name],
           :tweet_id => tweet_twitter_id,
           :from_twitter_user_profile_image_url => tweet_data[:tweet][:from_twitter_user_profile_image_url]
         }
       }
      end
      new_trend.age = age.to_i
      new_trend.started_at = (Time.now.utc-age)
      new_trend.ended_at = Time.now.utc  
      new_trend.tweets_count = data[:tweets].size
      new_trend.save
    end
  end

  task :reset_displayed_count => :environment do
    Trend.all.each do |t| t.displayed_count = 0; t.save end
  end
  
  task :find_trending_words => :environment do
    trends = Tweet.trending_words
    
    puts "Storing #{trends.count} trends in Mongo."
    
    trends.each do |trend|
      trend[:tweets].collect! { |tweet| tweet.to_post }

      Post.create({
        :type => "trend",
        :data => {
          :tweets => trend[:tweets],
          :keyword => trend[:keyword]
        }
      })
    end
  end
  
  task :find_most_positive_tweets => :environment do
    positive_tweets = Tweet.most_positive_tweets 
 
    positive_tweets.collect! { |tweets, frequency| [tweets.to_post, frequency] }

    puts "Storing #{positive_tweets.count} of the most positive tweets in Mongo."
    
    positive_tweets.each do |tweet|
      Post.create({
        :type => 'positive',
        :data => {
          :tweets => tweet[0],
          :frequency => tweet[1]
        }
      })      
    end
  end
  
  task :find_moods => :environment do
    moods = Tweet.mood
    moods.collect! { |mood, tweets| [mood, tweets.collect! { |tweet| tweet.to_post }] }
    
    moods.each do |mood|
      puts "Inserting #{mood[1].count} \"#{mood[0]}\" tweets in Mongo."
      Post.create({
        :type => "mood",
        :data => {
          :mood => mood[0],
          :tweets => mood[1]
        }
      })
    end
  end
end