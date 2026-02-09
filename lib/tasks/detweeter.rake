desc "download tweets from search params"
task :detweeter => :environment do
  forever = true
  
  while forever do
    
    # Possible Params: q, ands, phrase, ors, nots, tag, lang, from, to, ref, near, within, units, since, until, rpp, page

    # twitter_search_params = {:tag => "IIDEX09", :lang => 'en', :rpp => '100'} 
    twitter_search_params = Setting.find_by_name('twitter_search_params').values

    # newest_tweet = Tweet.find(:all, :select => "twitter_tweet_id", :limit => 100, :order => "twitter_tweet_id DESC").reverse
    # twitter_search_params.merge!(:since_id => newest_tweet.first.twitter_tweet_id) if newest_tweet.first && newest_tweet.size >= 20
    
    new_tweets = []
    for query in twitter_search_params[:queries]
    
      search_params = {:q => query, :page => 1}.merge(twitter_search_params.except(:queries))
      DETWEET_LOG.info "Searching with #{search_params.inspect}...\n"
      begin
        twitter_search = Twitter.search(search_params)
      rescue
        retry
      end
      DETWEET_LOG.error "Error searching #{search_params.inspect}" and next unless twitter_search
      
      DETWEET_LOG.info "Results: #{twitter_search['results'].size} Tweets from #{twitter_search.except('results').inspect} \n"
  
      new_tweets << twitter_search['results']
      new_tweets.flatten!
    
      previous_since_id = twitter_search['since_id']
      previous_max_id = twitter_search['max_id']
      refresh_url_params = CGI.parse(twitter_search['refresh_url'].gsub(/^\?/, "")) if twitter_search["refresh_url"]
      refresh_since_id = refresh_url_params["since_id"].first
    
      next_page = 2 unless twitter_search['error'] == 'page parameter out of range'
        
      while next_page
        new_twitter_search_params = search_params.except(:since_id).merge(:page => next_page)

        DETWEET_LOG.info "Searching with #{new_twitter_search_params.inspect} \n"
        next_search = Twitter.search(new_twitter_search_params)

        if next_search && next_search != false && !next_search['error'] && next_search['results'].size > 0
          DETWEET_LOG.info "Results: #{next_search['results'].size} Tweets from #{next_search.except('results').inspect} \n" unless next_search == false
          new_tweets << next_search['results']
          new_tweets.flatten!
          next_page += 1
        else
          next_page = false
        end

      end
      
    end
    
    DETWEET_LOG.info "About to process #{new_tweets.size} tweets on #{Time.now}..."
    
    for t in new_tweets.sort_by{|t| t['id']}.reverse
      new_tweet = Tweet.new_from_twitter_json(t)
    end unless new_tweets.blank?
  
    twitter_usernames_for_favorites = Setting.find_by_name('twitter_usernames_for_favorites')
    for username in twitter_usernames_for_favorites[:values]
      DETWEET_LOG.info "Updating favorites for #{username}"
      favorite_tweets = Twitter.favorites(username)
      for favorite_tweet in favorite_tweets
        favorite_tweet_id = favorite_tweet['id']
        tweet = Tweet.find(:all, :conditions => ["status NOT IN (?) AND twitter_tweet_id = ?", [Tweet::Canned, Tweet::Important, Tweet::Expedite], favorite_tweet_id], :limit => 1)
        unless tweet.empty?
          DETWEET_LOG.info "...canning tweet #{tweet.id}"
          tweet.first.status = Tweet::Canned
          tweet.first.save
        end
      end
    end
    if ENV['continous']
      forever = true
      sleep 600
    else
      forever = false
    end
  end
end

namespace :detweeter do
  task :download_destination_images => :environment do
    options = {
      :save => true,
      :orphan_old_images => true, 
      :save_new_images => false, 
      :skip_inline_image_urls => true,
      :skip_raw_urls => true
    }    
    Tweet.with_image_destination_urls.each do |tweet|
      urls = tweet.all_urls(options)
      puts "reprocessing tweet #{tweet.id} with #{urls.size} urls: \n#{urls.join("\n")}"
      tweet.process_urls(options)
    end
  end
  task :redownload_twitpics => :environment do
    options = {
      :save => true,
      :orphan_old_images => true, 
      :save_new_images => false, 
      :skip_inline_image_urls => true,
      :skip_destination_urls => true      
    }
    Tweet.find(:all, :conditions => {:urls_contains => 'twitpic'}).each do |tweet|
      urls = tweet.all_urls(options)
      puts "reprocessing tweet #{tweet.id} with #{urls.size} urls: \n#{urls.join("\n")}"
      tweet.process_urls(options)
    end
  end
  
  task :redownload_url_images => :environment do
    options = {
      :save => true,
      :orphan_old_images => true, 
      :save_new_images => false, 
      :skip_inline_image_urls => true,
      :skip_destination_urls => true
    }
    Tweet.with_image_urls.each do |tweet|
      puts "reprocessing tweet #{tweet.id} with #{tweet.all_urls.size} urls: \n#{tweet.all_urls.join("\n")}"
      tweet.process_urls(options)
    end
  end
  
  task :redownload_snurls => :environment do
    options = {
      :save => true,
      :orphan_old_images => true, 
      :save_new_images => false, 
      :skip_destination_urls => true, 
      :skip_inline_image_urls => true
    }  
    Tweet.find(:all, :conditions => {:urls_contains => 'snurl'}).each do |tweet|
      urls = tweet.all_urls(options)
      puts "reprocessing tweet #{tweet.id} with #{urls.size} urls: \n#{urls.join("\n")}"
      tweet.process_urls(options)
    end
  end
  
  task :redownload_all_images => :environment do
    options = {
      :save => true,
      :orphan_old_images => true, 
      :save_new_images => false, 
      :skip_destination_urls => true, 
      :skip_inline_image_urls => true
    }  
    Tweet.with_potential_images.each do |tweet|  
      urls = tweet.all_urls(options)
      puts "reprocessing tweet #{tweet.id} with #{urls.size} urls: \n#{urls.join("\n")}"
      tweet.process_urls(options)
    end
  end
  
  task :redownload_dailyfix_images => :environment do
    options = {
      :save => true,
      :orphan_old_images => true, 
      :save_new_images => false, 
      :skip_raw_urls => true, 
      :skip_inline_image_urls => true
    }  
    Tweet.find(:all, :conditions => {:destination_urls_contains => 'dailyfix.interiordesign.net'}).each do |tweet|
      urls = tweet.all_urls(options)
      puts "reprocessing tweet #{tweet.id} with #{urls.size} urls: \n#{urls.join("\n")}"
      tweet.process_urls(options)
    end
  end
end