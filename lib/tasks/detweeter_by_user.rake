task :detweeter_by_user => :environment do
  if ENV['all'].blank?
    @people = [Person.find_by_twitter_user_name(ENV['person'])]
  else
    @people = Person.find(:all)
  end
  
  for person in @people    

      twitter_search_params = Setting.find_by_name('twitter_search_params').values

    # newest_tweet = Tweet.find(:all, :select => "twitter_tweet_id", :limit => 100, :order => "twitter_tweet_id DESC").reverse
    # twitter_search_params.merge!(:since_id => newest_tweet.first.twitter_tweet_id) if newest_tweet.first && newest_tweet.size >= 20
    
      new_tweets = []
    
      search_params = {:q => "from:#{person.twitter_user_name} AND neocon", :page => 1}.merge(twitter_search_params.except(:queries))
      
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
    
end