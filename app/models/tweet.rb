# require 'open-uri'

class Tweet < ActiveRecord::Base
  Unmoderated = 0
  Approved = 1
  Deleted = 2
  Spam = 3
  Banned = 4
  Canned = 5
  Important = 6
  Expedite = 7
  TwitterDeleted = 8
  
  StatusHash = {:unmoderated => Tweet::Unmoderated, :approved => Tweet::Approved, 
                :deleted => Tweet::Deleted, :spam => Tweet::Spam, :banned => Tweet::Banned, 
                :canned => Tweet::Canned, :important => Tweet::Important, :expedite => Tweet::Expedite, :twitter_deleted => Tweet::TwitterDeleted }

  Avatars = ["man", "boy", "woman", "dude"]
  
  AllAvatars = [Tweet::Avatars, Sponsor.avatars].flatten.uniq
  
  VisitUsAtDPTweets = [2161631591, 2168925078]
  
  belongs_to :author, :class_name => "Person", :foreign_key => :from_person_id #, :counter_cache => :sent_tweets_count
  belongs_to :receiver, :class_name => "Person", :foreign_key => :to_person_id #, :counter_cache => :received_tweets_count

  belongs_to :sponsor
  belongs_to :treatment
  
  has_many :images, :class_name => "TweetImage"
  
  attr_accessor :raw_tweet, :valid_destination_urls, :valid_inline_image_urls, :new_images
  
  validates_uniqueness_of :twitter_tweet_id
  validates_presence_of :processed_tweet_text, :raw_tweet_text
  
  named_scope :unmoderated, :conditions => {:status => Tweet::Unmoderated}
  named_scope :approved, :conditions => {:status => Tweet::Approved}
  named_scope :deleted, :conditions => {:status => Tweet::Deleted}
  named_scope :spam, :conditions => {:status => Tweet::Spam}
  named_scope :banned, :conditions => {:status => Tweet::Banned}
  named_scope :unapproved, :conditions => ["tweets.status != ?", Tweet::Approved]
  named_scope :new_or_approved, :conditions => ["tweets.status IN (?)", [Tweet::Approved, Tweet::Unmoderated]]
  named_scope :canned, :conditions => {:status => Tweet::Canned}
  named_scope :important, :conditions => {:status => Tweet::Important}
  named_scope :expedite, :conditions => {:status => Tweet::Expedite}
  named_scope :publishable, :conditions => ["tweets.status IN (?)", [Tweet::Approved, Tweet::Canned, Tweet::Important, Tweet::Expedite]]
  named_scope :tumbled, :conditions => ["tweets.tumbled_at IS NOT NULL"]

  named_scope :conversations, :conditions => ["tweets.to_twitter_user_name IS NOT NULL"]
  named_scope :retweets, :conditions => ["tweets.raw_tweet_text LIKE ?", "%RT%"]
  named_scope :about_dp, :conditions => ['tweets.raw_tweet_text LIKE ? OR tweets.raw_tweet_text LIKE ?', '%designerpages%', '%designer pages%']
  
  PositiveWords = ["happy", "good", "adore", "appeal", "awesome", "award", "best", "beautiful", "better", "brilliant", "comfy", "clean", "delightful", "distinctive", "enjoy", "enhance", "fair", "fab", "favorite", "favourite", "fun", "free", "friend", "fresh", "genius", "galore", "generous", "glamorous", "glorious", "grand", "gorgeous", "great", "impressive", "incredible", "inspire", "interesting", "joy", "love", "pleasure", "priceless", "proud", "quality", "radiant", "ravishing", "superb", "special", "tempt", "timless", "slick", "true", "trendy", "treasure", "unique", "valuable", "worth", "wow", "yay", "fantastic", "positive", ": )", ":)"]
  NegativeWords = ["not happy", "not good", "not adore", "not appeal", "not awesome", "not award", "not best", "not beautiful", "not better", "not brilliant", "not comfy", "not clean", "not delightful", "not distinctive", "not enjoy", "not enhance", "not fair", "not fab", "not favorite", "not favourite", "not fun", "not free", "not friend", "not fresh", "not genius", "not galore", "not generous", "not glamorous", "not glorious", "not grand", "not gorgeous", "not great", "not impressive", "not incredible", "not inspire", "not interesting", "not joy", "not love", "not pleasure", "not priceless", "not proud", "not quality", "not radiant", "not ravishing", "not superb", "not special", "not tempt", "not timless", "not slick", "not true", "not trendy", "not treasure", "not unique", "not valuable", "not worth", "not wow", "not yay", "not fantastic", "not positive", "not : )", "not :)", "sad", "bad", "terrible", "worst", "suck", "hard", "tired", "annoy", "difficult"]
  TrendWords = ["showroom", "furniture", "collection", "chicago", "design", "showroom", "citizen", 
    "green", "sustainable", "office", "system", "carpet", "davis", "ergoergo", "arcadia", "paoli", "falcon", "wieland", "ki", "party",
    "excited", "suite", "booth", "floor", "elevator", "inspiration", "chair", "tweet", "seminar", "keynote", "heller", "herman miller", 
    "steelcase", "hon", "Carter", "Majora", "Graves", "McCurry", "Behar", "Yves", "lighting", "healthcare", "green", "tiles", "vitra",
    "taxi", "line",
  ].uniq
  
  TrendsHash = {
    :location => {:words => "showroom, suite, booth, floor", :title => "Where is everyone @NeoCon?", :sidebar => "booths and showrooms"},
    :sitting_on => {:words => "sit, chair, seat, seating, ergoergo, ergo, task, lounge, sofa, couch, chairs, stool", :title => "#NeoCon11 is Sitting On:", :sidebar => "seating"},
    :civic_pride => {:words => 'chicago', :title => "Currently trending: Chicago", :sidebar => "chicago"},
    :keynotes => {:words => "keynote, petersen, wells, amy wells, russell, fisker, henrik", :title => "The Keynotes have people buzzing!", :sidebar => "keynotes"},
    :party => {:words => "reception, party, drinks, bar, beer, mar, margherita, drinks, wine, event", :title => "Where the parties at?", :sidebar => "parties"},
    :social => {:words => "chat, live, RT, citizen, bloggers, blog, tweet, twitter", :title => "Are you being social @NeoCon?", :sidebar => "social"},
    :favorite_brands => {:words => "planar, arcadia, davis, falcon, ki, paoli, allermuir", :title => "Currently trending exhibitors:", :sidebar => "exhibitors"},
    :product_trends => {:words => "office, system, carpet, tiles, lighting, chair, product, flooring, finishes, residential", :title => "Currently trending products:", :sidebar => "products"},
    :random => {:words => TrendWords.join(", "), :title => "People are buzzing about:", :sidebar => "random buzz"},
    :win => {:words => "win, raffle, giveaway, prize, entry, ipad, the game, game, hunt", :title => "Never won anything? Now is your chance!", :sidebar => "win stuff"},
    :giveaway => {:words => "giveaway, free", :title => "Somethings in life are free.", :sidebar => "free stuff"},
    :exciting => {:words => "excite, exciting, inspirational, happy, awesome, great, future, wow", :title => "Need somethings to be exicted about?", :sidebar => "exciting"},
    :flooring => {:words => "carpet, rug, floor, tiles, carpet tiles, capreting, tile, flooring", :title => "Floored by #NeoCon11?", :sidebar => "flooring"},
    :systems => {:words => "system, office system, office, cube, cubicle, unit", :title => "Cubes making you squared?", :sidebar => "office systems"},
    :internet => {:words => "internet, wireless, wifi, 3g, boingo, connection, network", :title => "Need Techsupport?", :sidebar => "internet"},
    :weather => {:words => "rain, sun, weather, wind, humid, hot, temp, cold, sunny, cloudy, overcast, fog", :title => "Talk about the weather:", :sidebar => "weather"},
    :smalltalk => {:words => "chat, hello, hi, welcome, morning, hey, bye, yo, wow", :title => "Making smalltalk @NeoCon", :sidebar => "small talk"},
  }
  
  SkipUrls = ['http://www.facebook.com/common/browser.php']
  
  ImageExtensions = ["gif", "jpg", "png", "jpeg"]
  
  ImageExtensionsRegex = /\.gif|\.jpg|\.jpeg|\.png|cdn\.cloudfiles\.mosso\.com/

  ImageServices = ["twitgoo", "yfrog", "twitpic", "tweetphoto", "pikchur", "picktor"]
  
  def self.approve_unmoderated!
    self.unmoderated.paginated_each{|tweet| tweet.update_attributes(:status => Tweet::Approved)}
  end
  
  def self.with_image_destination_urls
    tweets = []
    for image_service in ImageServices
      tweets << Tweet.find(:all, :conditions => {:destination_urls_contains => image_service})
    end
    tweets.flatten.uniq
  end

  def self.with_image_urls
    tweets = []
    for image_service in ImageServices
      tweets << Tweet.find(:all, :conditions => {:urls_contains => image_service})
      tweets << Tweet.find(:all, :conditions => {:destination_urls_contains => image_service})      
      tweets << Tweet.find(:all, :conditions => {:inline_image_urls => image_service})            
    end
    for image_extension in ImageExtensions
      tweets << Tweet.find(:all, :conditions => {:urls_contains => image_extension})
      tweets << Tweet.find(:all, :conditions => {:destination_urls_contains => image_extension})      
      # tweets << Tweet.find(:all, :conditions => {:inline_image_urls => image_extension})            
    end
    tweets.flatten.uniq
  end
  
  def self.with_images
    tweets = []
    tweets << Tweet.find(:all, :conditions => {:id => TweetImage.parents.collect(&:tweet_id).flatten.compact})
    tweets.flatten.uniq
  end
  
  def self.with_potential_images
    tweets = []
    tweets << Tweet.with_image_destination_urls
    tweets << Tweet.with_images
    tweets << Tweet.with_image_urls
    tweets.flatten.uniq
  end
  
  def self.status(s)
    if s.is_a?(String) || s.is_a?(Symbol)
      StatusHash[s.downcase.to_sym]
    elsif s.is_a?(Integer)
      StatusHash.invert[s]
    end
  end

  def to_post
    {
      :processed_tweet_text => self.processed_tweet_text,
      :from_twitter_user_name => self.from_twitter_user_name,
      :from_twitter_user_profile_image_url => self.from_twitter_user_profile_image_url,
      :tweeted_at => self.tweeted_at
    }
  end

  def self.currently_trending(opts = {})
    opts[:age] ||= 6.hours
    opts[:trend_limit] ||= 10 # Number of trends calculated.
    opts[:trend_hash] ||= false

    if opts[:trend_hash]
      self.currently_trending_by_hash(opts)
    else
      self.currently_trending_by_words(opts)
    end
  end
  
  def self.currently_trending_by_hash(opts = {})
    opts[:age] ||= 6.hours
    opts[:trend_limit] ||= 10 # Number of trends calculated.
    opts[:tweet_limit] ||= 6
    
    trending_topics = {}
    trend_frequency_in_tweets = {}
    
    TrendsHash.each do |topic|
      condition_array  = ["("]
      topic_words = topic.last[:words].split(",").map{|w| w.downcase.strip}.uniq
      puts "Trending #{topic.first.to_s} based on #{topic_words.size} words"
      topic_words.each_with_index do |word, i|
        condition_array[0] += 'tweets.raw_tweet_text LIKE ?'
        condition_array.push("% #{word} %")
        condition_array[0] += ' OR ' unless i == topic_words.length-1
      end

      condition_array[0] += ") AND tweeted_at >= ?"
      condition_array.push(Time.now.utc-opts[:age])

      trending_topics[topic.first] = {:all_tweets => self.publishable.find(:all, :conditions => condition_array), :trending_word_count => 0, :tweets => {}, :sidebar => topic.last[:sidebar]}
      trending_topics[topic.first][:total] = trending_topics[topic.first][:all_tweets].size
      
      puts "Found #{trending_topics[topic.first][:total]} tweets that contain trending words and are less than #{opts[:age]/3600.to_i} hours old."
      
      puts "Counting the frequencies.  This might take a while."

      # Frequencies.
      frequencies = {}

      all_words = []  

      trending_topics[topic.first][:all_tweets].each_with_index do |tweet, i|
        puts "starting tweet #{i}"
        normalized_tweet_text = tweet.normalized_text_for_trend
        all_words << normalized_tweet_text
        #I Want to Count the Occurence of each topic word in the tweet
        frequency_in_tweet = 0
        topic_words.each do |topic_word|
          frequency_in_tweet += normalized_tweet_text.grep(/\s#{topic_word.downcase}\s/).size
          puts "looking for #{topic_word} in #{normalized_tweet_text}, found #{normalized_tweet_text.grep(/\s#{topic_word.downcase}\s/).size}"          
        end
        puts "trend words occured #{frequency_in_tweet} times in tweet #{tweet.id}"
        trending_topics[topic.first][:tweets][tweet.twitter_tweet_id] = {:score => frequency_in_tweet, :tweet => tweet} if frequency_in_tweet > 0
        trending_topics[topic.first][:trending_word_count] += frequency_in_tweet
      end
      
      # all_words.flatten!
      # 
      # topic_words.each do |topic_word|
      #   frequencies[topic_word.to_sym] = all_words.grep(/\s#{topic_word.downcase}\s/).size
      #   trending_topics[topic.first][:trending_word_count] += frequencies[topic_word.to_sym]
      #   puts "Frequency of #{topic_word} = #{frequencies[topic_word.to_sym]}"
      #   all_words.delete(topic_word)
      #   puts "All words was #{all_words.size+frequencies[topic_word.to_sym]} and is now #{all_words.size}"
      # end
      
      # frequencies = frequencies.sort {|a,b| a[1]<=>b[1]}.reverse
      # trending_topics[topic.first][:trending_words] = frequencies.first(opts[:trend_limit])
    end
    trending_topics = trending_topics.sort {|a,b| a[1][:trending_word_count]<=>b[1][:trending_word_count]}.reverse
    
    trending_tweets = {}
    
    trending_topics.each do |t|
      # This should only be keeping the top 5-6 or six tweets...
      trending_tweets[t.first.to_sym] = t.last.except(:all_tweets) if t.last[:trending_word_count] > 0
    end
    trending_tweets.sort {|a,b| a[1][:trending_word_count]<=>b[1][:trending_word_count]}.reverse
  end
  
  def self.currently_trending_by_words(opts = {})
    opts[:age] ||= 6.hours
    opts[:trend_limit] ||= 10 # Number of trends calculated.
    opts[:trend_hash] ||= false
    opts[:words] ||= TrendWords
    # Find all tweets that contain trending words.
    condition_array  = ["("]
    opts[:words].each_with_index do |word, i|
      condition_array[0] += 'tweets.raw_tweet_text LIKE ?'
      condition_array.push("% #{word} %")
      condition_array[0] += ' OR ' unless i == opts[:words].length-1
    end
    condition_array[0] += ") AND tweeted_at >= ?"
    condition_array.push(Time.now.utc-opts[:age])

    trending_tweets = self.publishable.find(:all, :conditions => condition_array)    

    puts "Found #{trending_tweets.count} tweets that contain trending words and are less than #{opts[:age]/3600.to_i} hours old."

    puts "Counting the frequencies.  This might take a while."

    # Frequencies.
    frequencies = {}

    all_words = []  

    trending_tweets.each_with_index do |tweet, i|
      puts "starting tweet #{i}"
      all_words << tweet.normalized_text_for_trend
    end

    all_words.flatten!
        
    opts[:words].each do |trend_word|
      frequencies[trend_word.to_sym] = all_words.grep(/\s#{trend_word.downcase}\s/).size
      puts "Frequency of #{trend_word} = #{frequencies[trend_word.to_sym]}"
      all_words.delete(trend_word)
      puts "All words was #{all_words.size+frequencies[trend_word.to_sym]} and is now #{all_words.size}"
    end
    
    frequencies = frequencies.sort {|a,b| a[1]<=>b[1]}.reverse
    trending_words = frequencies.first(opts[:trend_limit])
  end
  
  def self.trending_tweets(opts = {})
    opts[:age] ||= 6.hours
    opts[:tweet_limit] ||= 10 # Number of trends calculated.
    opts[:trend_hash] ||= false
    opts[:trend_limit] ||= 5
    
    trends = Tweet.currently_trending(opts)

    trending_tweets = {}
    if opts[:trend_hash]
      return trends
    else

      for trend in trends
        tweets = Tweet.publishable.find(:all, :conditions => {:tweeted_at_gte => (Time.now.utc-opts[:age]), :raw_tweet_text_contains => " #{trend.first.to_s} "})
        trending_tweets[trend.first.to_sym] = tweets
      end
    
      return trending_tweets
    end
  end
  
  def normalized_text_for_trend
    return @normalized_text_for_trend if @normalized_text_for_trend
    raw_text = self.raw_tweet_text

    unless raw_text.blank?
      
      urls_to_remove = self.all_urls
      for url in urls_to_remove.sort_by{|u| u.length}.reverse # get the biggest ones out first
        raw_text.gsub!(url.strip, "")
      end
      
      raw_text_without_periods = raw_text.gsub(".", "").downcase

      raw_text_without_commas = raw_text_without_periods.gsub(",", " ")

      raw_text_without_question_marks = raw_text_without_commas.gsub("?", " ")

      raw_text_without_exclamation_marks = raw_text_without_question_marks.gsub("!", " ")

      raw_text_without_parenthesis = raw_text_without_exclamation_marks.gsub("(", " ").gsub(")", " ")

      raw_text_without_quotes = raw_text_without_parenthesis.gsub("\"", " ").gsub("'", " ")

      raw_text_without_punctuation = raw_text_without_quotes

      raw_text_without_common_words = " #{raw_text_without_punctuation} "
    end
    @normalized_text_for_trend = raw_text_without_common_words.blank? ? [] : raw_text_without_common_words.split.map{|w| " #{w.strip.downcase} "}
  end

  def self.unique_destination_urls
    Tweet.find(:all, :select => "DISTINCT destination_urls")
  end
  
  def self.unique_inline_image_urls
    Tweet.find(:all, :select => "DISTINCT inline_image_urls")
  end
  
  def self.unique_links_count
    (self.unique_destination_urls.size-1)+(self.unique_inline_image_urls.size-1)
  end

  def self.current_last_twitter_tweet_id(last_twitter_tweet_id = null)
    if last_twitter_tweet_id
      possible_last_tweet = Tweet.find_by_twitter_tweet_id(last_twitter_tweet_id)
      return possible_last_tweet.twitter_tweet_id if possible_last_tweet.status == Tweet::Approved
    end

    age = Setting.find_by_name('default_stream_age').values

    last_tweet_time = Time.now.utc - age

    current_last_tweet = Tweet.approved.find(:all, :limit => 1, :conditions => ["tweeted_at >= ?", last_tweet_time], :order => "twitter_tweet_id ASC")
    attempts = 0
    while (current_last_tweet.empty? && attempts <= 10)
      age = age*(1.5)
      RAILS_DEFAULT_LOGGER.info "searching #{attempts} - #{(Time.now.utc - (age))}"
      current_last_tweet = approved.find(:all, :limit => 1, :conditions => ["tweeted_at >= ?", (Time.now.utc - (age))], :order => "twitter_tweet_id ASC")
      attempts += 1
    end
    unless current_last_tweet.empty?
      return current_last_tweet.first.twitter_tweet_id
    end  
  end
  
  def self.find_canned(opts = {})
    # First Find Expedited Tweets
    expedite_tweets_for = Setting.find_by_name('expedite_tweets_for').values
    expedite_tweet_time = Time.now.utc - expedite_tweets_for

    # Find Expedited Tweets where the expedited_at time is still current, which means that it's older then the expedite_tweet_time 

    # raise "Time is #{Time.now.utc}, expedite tweets for #{expedite_tweets_for}, which means find all expedited tweets that are older then #{expedite_tweet_time}"
    # raise expedite_tweet_time.inspect
    expedited_tweets = expedite.find(:all, :limit => opts[:limit], :include => [:images], :conditions => ["expedited_at >= ?", expedite_tweet_time], :order => "twitter_tweet_id DESC") # Get the newest expedited tweets
    
    if expedited_tweets.size == opts[:limit]
      return expedited_tweets
    else
      # How many tweets do we need?
      still_need_count = opts[:limit] - expedited_tweets.size
      important_tweet_count = ((Setting.find_by_name('important_tweet_percentage').values.to_i/100.00) * still_need_count).floor
      important_tweets = important.find(:all, :limit => important_tweet_count, :order => "RAND()", :include => [:images])
      canned_tweet_count = still_need_count - important_tweets.size
      canned_tweets = canned.find(:all, :limit => canned_tweet_count, :order => "RAND()", :include => [:images])
    end
    
    # raise "Got #{expedited_tweets.size} expedited tweets, #{important_tweets.size} important tweets, and #{canned_tweets.size} canned tweets"
    # Giving back a uniq array of tweets ordered by their importance making note to only give the limit amount
    return [expedited_tweets, important_tweets, canned_tweets].flatten.uniq.sort_by{|t| t.status}.reverse[0..opts[:limit]]
    # raise expedited_tweets.inspect
  end
    
  def self.stream(opts = {})
    opts[:last_twitter_tweet_id] = Tweet.current_last_twitter_tweet_id(opts[:last_twitter_tweet_id])
    opts[:limit] ||= 20
    opts[:start_twitter_tweet_id] = 1
    opts[:screen_id] ||= 'default'
    opts[:limit] = opts[:limit].to_i
    
    RAILS_DEFAULT_LOGGER.info "Streaming tweets > #{opts[:last_twitter_tweet_id]}, limit #{opts[:limit]}, for screen #{opts[:screen_id]}"
    
    # Find opts[:limit] New Tweets with TwitterTweetId > opts[:last_tweet_id_was] ORDER BY lowest TwitterId so the Oldest are First
    new_tweets = approved.find(:all, :limit => opts[:limit], :include => [:images], :conditions => ["twitter_tweet_id > ?", opts[:last_twitter_tweet_id]], :order => "twitter_tweet_id ASC")
    
    RAILS_DEFAULT_LOGGER.info "Newest tweet for Stream #{new_tweets.first.id}" if new_tweets.first
    
    # How many canned tweets do we need? 
    canned_tweet_count = ((Setting.find_by_name('canned_tweet_percentage').values.to_i/100.00) * opts[:limit]).ceil

    space_in_stream = opts[:limit] - new_tweets.size

    slice_stream_size = (opts[:limit] - new_tweets.size - canned_tweet_count)
    
    RAILS_DEFAULT_LOGGER.info "new tweet size #{new_tweets.size}, canned tweet count #{canned_tweet_count}, space in stream #{space_in_stream}, slice_stream_size #{slice_stream_size}"

    # if after canned tweets and new tweets there are still open space, no tweets removed     
    if slice_stream_size < 0
      # remove from end of queue given canned tweet size, find size, and limit
      RAILS_DEFAULT_LOGGER.info "Slicing #{slice_stream_size.abs}"
      new_tweets.slice!(slice_stream_size, canned_tweet_count)
    else
      canned_tweet_count = canned_tweet_count+slice_stream_size
    end
    
    RAILS_DEFAULT_LOGGER.info "getting #{canned_tweet_count} cause we only have #{new_tweets.size} and the limit is #{opts[:limit]}"
    
    canned_tweets = Tweet.find_canned({:limit => canned_tweet_count, :last_twitter_tweet_id => opts[:last_twitter_tweet_id]})    
    
    # Insert Canned Tweets
    
    for canned_tweet in canned_tweets
      # mix the canned tweets and the old ones into the tweet order making sure that they arent in the first and last position
      magic_position = rand(new_tweets.length)
      attempts = 0
      until ((magic_position != 0 && magic_position != new_tweets.length) || (attempts >= 5))
        magic_position = rand(new_tweets.length)
        attempts += 1
      end
      new_tweets.insert(rand(new_tweets.length), canned_tweet)
    end

    # if opts[:screen_id] != 'seamless' && opts[:screen_id] != 'web'
    #   visit_us_at_dp_tweet = Tweet.random_visit_us_at_dp_tweet
    # end
    
    # if visit_us_at_dp_tweet 
    # now there should be an array that starts with the oldest tweet > opts[:last_tweet_id_was] (so the lowest tweet_id)
    # and ends with the newest tweet (greatest tweet_id), with some random tweets inserted in the center, not ruining the order
    
    return new_tweets
  end
  
  def self.random_visit_us_at_dp_tweet
    find_by_twitter_tweet_id(VisitUsAtDPTweets[rand(VisitUsAtDPTweets.length)])
  end
  
  def expedite?
    return true if self.status == Tweet::Expedite
  end
  
  def to_hash(opts = {})
    tweet_hash = self.attributes
    tweet_hash.merge!(
      :images => self.images.collect(&:attributes)
    ) unless self.images.empty?
    tweet_hash.merge!(
      :author => self.author.attributes
    ) if self.author 
    tweet_hash.merge!(
      :sponsor => self.sponsor.attributes
    ) if self.sponsor
    tweet_hash.merge!(
      :treatment => self.treatment.attributes
    ) if self.treatment
    return tweet_hash
  end
  
  def to_raw_tweet
    {
      :from_user_id => self.from_twitter_user_id,
      :to_user_id => self.to_twitter_user_id,
      :id => self.twitter_tweet_id,
      :from_user => self.from_twitter_user_name,
      :profile_image_url => self.from_twitter_user_profile_image_url,
      :text => self.raw_tweet_text,
      :to_user => self.to_twitter_user_name,
      :iso_language_code => self.iso_language_code,
      :created_at => self.tweeted_at
    }
  end

  def self.new_from_twitter_url(raw_tweet_url)
    # http://twitter.com/SGArcht/status/2267481604
    processed_url = raw_tweet_url.strip.gsub("http://", "").gsub("twitter.com/", "").gsub("www.", "")
    from_twitter_user_name, twitter_tweet_id = processed_url.split("/status/")[0], processed_url.split("/status/")[1]
    
    # DETWEET_LOG.info "Skipping #{twitter_tweet_id} because it already exists" and 
    return if find_by_twitter_tweet_id(twitter_tweet_id)  
    
    # Deprecate any use of the twitter_user_id and use twitter_username
    tweet = Tweet.new({
      :twitter_tweet_id => twitter_tweet_id,
      :from_twitter_user_name => from_twitter_user_name,
      :valid_inline_image_urls => [],
      :valid_destination_urls => [],
      :new_images => [],
      :iso_language_code => 'en'
    })
    
    tweet.tweeted_at = tweet.tweeted_at_from_twitter_tweet_page_doc
    tweet.to_twitter_user_name = tweet.to_twitter_user_name_from_twitter_tweet_page_doc    
    tweet.raw_tweet_text = tweet.raw_tweet_text_from_twitter_tweet_page_doc

    tweet.post_process    
    return tweet
  end

  def raw_tweet_text_from_twitter_tweet_page_doc
    raw_tweet_text_from_twitter = (self.twitter_tweet_page_doc/"span.entry-content").collect{|e| e.inner_text}.first
    return raw_tweet_text_from_twitter unless raw_tweet_text_from_twitter.blank?
  end
  def to_twitter_user_name_from_twitter_tweet_page_doc
    to_person_twitter_user_name = (self.twitter_tweet_page_doc/"span.entry-content a").collect{|a| a.inner_text if a.get_attribute("href") =~ /^\// }.first
    return to_person_twitter_user_name unless to_person_twitter_user_name.blank?
  end

  def tweeted_at_from_twitter_tweet_page_doc
    begin
      tweeted_at_from_twitter = Time.parse((self.twitter_tweet_page_doc/"span.published").collect{|e| e.inner_text}.first).utc if self.twitter_tweet_page_doc
    rescue
    end
    return tweeted_at_from_twitter unless tweeted_at_from_twitter.blank?
  end
  
  # Concerned with Parsing / Detweeting
  def self.new_from_twitter_json(raw_tweet)
    raw_tweet.symbolize_keys!
    
    # DETWEET_LOG.info "Skipping #{raw_tweet[:id]} because it already exists" and 
    return if find_by_twitter_tweet_id(raw_tweet[:id])  
    
    tweet = Tweet.new({
      :raw_tweet => raw_tweet,
      :from_twitter_user_id => raw_tweet[:from_user_id],
      :to_twitter_user_id => raw_tweet[:to_user_id],
      :twitter_tweet_id => raw_tweet[:id],
      :from_twitter_user_name => raw_tweet[:from_user],
      :from_twitter_user_profile_image_url => raw_tweet[:profile_image_url],
      :raw_tweet_text => raw_tweet[:text],
      :to_twitter_user_name => raw_tweet[:to_user],
      :iso_language_code => raw_tweet[:iso_language_code],
      :tweeted_at => raw_tweet[:created_at],
      :valid_inline_image_urls => [],
      :valid_destination_urls => [],
      :new_images => []
    })
    
    tweet.post_process
    return tweet
  end
  
  def post_process
    DETWEET_LOG.info "Creating Tweet from #{self.twitter_tweet_id}"
    DETWEET_LOG.info "#{self.twitter_tweet_url}"        
    # Assign From Person    
    self.assign_from_person
    # Assign To Person
    self.assign_to_person
    # Parse URLS from Tweets
    self.parse_urls
    # Process Destination URLS / Image URLS
    self.process_urls
    # Process Tweet Text
    self.process_tweet_text
    # Process Tweet HTML
    self.process_twitter_tweet_html
    
    # Assign Sponsor
    self.assign_sponsor
    # Assign Treatment
    self.assign_treatment
    # Assign Tweet Avatar
    self.assign_avatar
    # Assign Status
    self.assign_status
    
    # Validate
    
    # Save
    self.save
    
    self.save_new_images
  end
  
  def assign_status
    case self.author.status
      when Person::Trusted
        self.status = Tweet::Approved
      when Person::Banned
        self.status = Tweet::Banned
      else
        self.status = Tweet::Unmoderated
    end
    if self.sponsor
      self.status = Tweet::Approved
    end
    if self.deleted_tweet?
      self.status = Tweet::TwitterDeleted
    end
  end
    
  def save_new_images
    if @new_images && !@new_images.empty?
      self.images << @new_images
    end
  end
  
  def assign_sponsor
    #s = Sponsor.find(:all, :conditions => ["(?) IN (twitter_user_names)", self.from_twitter_user_name])
    s = Sponsor.find(:all, :conditions => "twitter_user_names like \"%#{self.from_twitter_user_name}%\"")
    if s.first
      self.sponsor = s.first
    end
  end
  
  def assign_treatment
    if self.sponsor
      self.treatment_id = self.sponsor.choose_treatment
    else
      self.treatment_id = 1
    end
  end
  
  def assign_avatar
    if self.sponsor
      self.avatar = self.sponsor.avatar
    else
      self.avatar = Tweet::Avatars[rand(Tweet::Avatars.size)]
    end
  end
  
  def raw_tweet_text
    return @raw_tweet_text if @raw_tweet_text
    @raw_tweet_text = self.twitter_tweet_doc.inner_text if self.twitter_tweet_doc
  end
    
  def process_tweet_text
    return if self.raw_tweet_text.blank?
    bad_words = self.raw_tweet_text.match(/#{BAD_WORDS.join("|")}/)
    clean_text = self.raw_tweet_text.gsub("(expand)", "")
    #.gsub(/#{BAD_WORDS.join("|")}/, "")
    self.processed_tweet_text = clean_text
  end
  
  def parse_urls
    if self.deleted_tweet?
      self.urls ||= URI.extract(self.raw_tweet_text, "http").join(",") if self.raw_tweet_text
    else
      self.urls ||= URI.extract((self.twitter_tweet_doc/"a").collect{|e| e.get_attribute("href").to_s}.join(" "), "http").join(",") if self.twitter_tweet_doc
    end
    if self.urls.blank?
      self.urls = nil
    end
  end
  
  def all_urls(opts = {})
    total_urls = []
    opts[:skip_raw_urls] ||= false
    opts[:skip_destination_urls] ||= false
    opts[:skip_inline_image_urls] ||= false

    possible_urls = []
    
    possible_urls << self.urls unless opts[:skip_raw_urls]
    possible_urls << self.destination_urls unless opts[:skip_destination_urls]
    possible_urls << self.inline_image_urls unless opts[:skip_inline_image_urls]
            
    [possible_urls].flatten.compact.each do |s|
      total_urls << s.split(",") if s.is_a?(String)
      total_urls << s.flatten.compact.map{|t| t.to_s.split(",")} if s.is_a?(Array)
    end
    return total_urls.flatten.compact.uniq
  end
    
  def process_urls(opts = {})
    opts[:save] ||= false
    opts[:orphan_old_images] ||= false
    opts[:save_new_images] ||= false
    opts[:skip_raw_urls] ||= false
    opts[:skip_destination_urls] ||= false
    opts[:skip_inline_image_urls] ||= false
    
    @valid_destination_urls, @valid_inline_image_urls, @new_images = [], [], [] unless self.new_record?
    
    self.images.parents.each{|img| img.tweet_id = nil; img.save} if opts[:orphan_old_images]
    
    self.all_urls(opts).each{|u| process_url(u.to_s.strip)}

    self.destination_urls = @valid_destination_urls.join(",")
    self.inline_image_urls = @valid_inline_image_urls.join(",")
    
    self.save_new_images if opts[:save_new_images]
    self.save if opts[:save]
  end
      
  def process_url(url)
    @process_url_calls ||= 0
    url = "#{"http://" unless url =~ /^http/}#{url}"
    url = "http://twitpic.com/show/full/#{url.split("http://twitpic.com/")[1]}" if url =~ /^http:\/\/twitpic\.com/
        
    # Facebook URL Correction
    if url =~ /^http:\/\/www\.facebook\.com\/\?ref=home#!/
      url = url.gsub("?ref=home#!/", "")
    end
    
    DETWEET_LOG.info "...processing #{url}"
    DETWEET_LOG.info "...skipping #{url} because it's in the fUrls Array" and return if SkipUrls.include?(url)
    DETWEET_LOG.info "...skipping #{url} because it's been tried over #{@process_url_calls} times" and return if @process_url_calls >= 25
    
    if url.to_s =~ URL_VALIDATION_REGEX
      if !(url.to_s =~ /^https:\/\//) && !(url.to_s =~ /\.pdf/) && !(url.to_s.include?('metropolismag.com')) && !(url.to_s.include?('sitbetter.com'))
        begin # check header response
          if url =~ /^http:\/\/3rings\.designerpages\.com\/2011\//
            url = url.split("?")[0]
          end
                    
          uri_of_url = URI.parse(url)
          
          
          patron_session = Patron::Session.new
          patron_session.headers['User-Agent'] = 'Mozilla/5.0'
          patron_session.connect_timeout = 10000
          patron_session.timeout = 100
          
          patron_session.timeout = 5000 if url.match(ImageExtensionsRegex)
          
          twitter_response = patron_session.get(url)
          
            @process_url_calls += 1
            case twitter_response.status
              when 200
                url = twitter_response.url || twitter_response.headers['Location'] || twitter_response.headers['location']
                
                if url =~ /^http:\/\/www\.facebook\.com\/\?ref=home#!/
                  DETWEET_LOG.info "...fixing facebook url #{url} to #{url.gsub("?ref=home#!/", "")}"
                  process_url(url.gsub("?ref=home#!/", ""))
                elsif url =~ /^http:\/\/twitgoo\.com/
                  DETWEET_LOG.info "...getting TwitGoo Pic"
                  response_doc = Nokogiri::HTML(twitter_response.body)
                  image_url = URI.extract((response_doc/"img#fullsize").first.get_attribute("src").to_s).first
                  DETWEET_LOG.info "......found TwitGoo Pic at #{image_url}"
                  process_url(image_url)
                elsif url =~ /^http:\/\/tweetphoto.com/
                  DETWEET_LOG.info "...getting Tweetphoto Pic"
                  response_doc = Nokogiri::HTML(twitter_response.body)
                  image_url = URI.extract((response_doc/"a#search-anchor").first.get_attribute("href").to_s).first
                  DETWEET_LOG.info "......found Tweetphoto Pic at #{image_url}"
                  process_url(image_url)
                elsif url =~ /^http:\/\/yfrog\.com/                  
                  DETWEET_LOG.info "...getting YFrog Pic"
                  response_doc = Nokogiri::HTML(twitter_response.body)
                  image_url = URI.extract((response_doc/"img#main_image").first.get_attribute("src").to_s).first
                  DETWEET_LOG.info "......found YFrog Pic at #{image_url}"
                  process_url(image_url)                  
                elsif url =~ /^http:\/\/twitpic\.com/ && !url.include?('show/full')
                  DETWEET_LOG.info "...getting Twitpic"
                  process_url(url) 
                elsif url =~ /^http:\/\/ping\.fm/
                  DETWEET_LOG.info "...getting HTML from ping.fm"
                  response_doc = Nokogiri::HTML(twitter_response.body)
                  new_url = URI.extract((response_doc/"meta[@http-equiv=refresh]").to_s).first
                  process_url(new_url)
                elsif url.include?('facebook.com') && url.include?('photo.php')
                  DETWEET_LOG.info "...getting Facebook photo"
                  response_doc = Nokogiri::HTML(twitter_response.body)
                  image_url = URI.extract((response_doc/"img#myphoto").first.get_attribute("src").to_s).first
                  DETWEET_LOG.info "......found image on facebook #{image_url}"
                  process_url(image_url)
                  @valid_destination_urls << url                
                elsif url =~ /^http:\/\/dailyfix\.interiordesign\.net\/products/
                  DETWEET_LOG.info "...getting HTML from DailyFix"
                  response_doc = Nokogiri::HTML(twitter_response.body)
                  image_docs = [(response_doc/"div.entry-content img.size-full")].flatten
                  for img in image_docs
                    next unless img && img.name == "img"
                    image_url = URI.extract(img.get_attribute("src").to_s).first
                    DETWEET_LOG.info "......found image on DailyFix #{image_url}"
                    process_url(image_url)
                  end
                  @valid_destination_urls << url
                elsif url =~ /^http:\/\/vimeo\.com/
                  DETWEET_LOG.info "...getting Vimeo Video Thumbnail"
                  response_doc = Nokogiri::HTML(twitter_response.body)
                  image_url = URI.extract((response_doc/"link[rel=image_src]").first.get_attribute("href").to_s).first
                  DETWEET_LOG.info "......found Vimeo Video Thumbnail at #{image_url}"
                  process_url(image_url)                                                      
                elsif url =~ /^http:\/\/3rings\.designerpages\.com\/2011\//
                  DETWEET_LOG.info "...getting HTML from 3rings"
                  response_doc = Nokogiri::HTML(twitter_response.body)
                  image_url = URI.extract((response_doc/"div.image-left img").first.get_attribute("src").to_s).first
                  DETWEET_LOG.info "......found image on 3rings #{image_url}"
                  process_url(image_url)
                  @valid_destination_urls << url
                elsif url.match(ImageExtensionsRegex)
                  DETWEET_LOG.info "...getting image #{url}"
                  original_content_type = twitter_response.headers['Content-Type'] || twitter_response.headers['content-type']
                  if original_content_type.is_a?(Array)
                    original_content_type = original_content_type.last
                  end
                  if original_content_type.downcase == 'application/octet-stream' && File.basename(uri_of_url.path).to_s =~ ImageExtensionsRegex
                    content_type = 'image/png'
                  else
                    content_type = original_content_type.downcase
                  end
                  new_image = TweetImage.new(:temp_data => twitter_response.body, :filename => "#{File.basename(uri_of_url.path)}.png", :content_type => "image/png", :original_url => url) #:content_type => content_type, 
                  new_image.tweet_id = self.id unless self.new_record?
                  if new_image.save
                    @new_images << new_image 
                    @valid_inline_image_urls << url
                  else
                    DETWEET_LOG.info "...error saving image #{url}"
                  end
                else
                  @valid_destination_urls << url
                end
              when 300, 301, 302, 303, 307
                DETWEET_LOG.info "...finding redirect from shortened URL"
                DETWEET_LOG.info "......#{twitter_response.url || twitter_response.headers['Location'] || twitter_response.headers['location']}"
                process_url(twitter_response.url || twitter_response.headers['Location'] || twitter_response.headers['location'])
              else
                raise "Error Status Code #{twitter_response.status}"
            end
          # end
        rescue Timeout::Error => e
          DETWEET_LOG.error "Timed Out on #{url} - #{e.inspect}"        
        rescue SocketError
          DETWEET_LOG.error "Socket Error on #{url} - #{e.inspect}"        
        rescue => e # Recover on DNS failures..
          DETWEET_LOG.error "Unknown Error on #{url} - #{e.inspect}"        
        end
      else
        @valid_destination_urls << url
      end
    end
  end
  
  def twitter_tweet_url
    @twitter_tweet_url ||= "http://twitter.com/#{self.from_twitter_user_name}/status/#{self.twitter_tweet_id}"
  end

  def deleted_tweet?
    if @deleted_tweet == :true
      return true
    elsif @deleted_tweet == :false
      return false
    end
    self.twitter_tweet_page_doc 
    return @deleted_tweet == :true ? true : false
  end
  
  def twitter_tweet_page_uri
    @twitter_tweet_page_uri ||= URI.parse(self.twitter_tweet_url)
  end
  
  def twitter_tweet_page_doc
    if @twitter_tweet_page_doc == :false
      return false
    elsif @twitter_tweet_page_doc
      return @twitter_tweet_page_doc
    else
      begin
        patron_session = Patron::Session.new
        patron_session.headers['User-Agent'] = 'Mozilla/5.0'
        patron_session.connect_timeout = 10000
        patron_session.timeout = 100
        
        begin
          twitter_response = patron_session.get(self.twitter_tweet_url)
        rescue Timeout::Error => e      
          DETWEET_LOG.warn "...timed out trying to get #{self.twitter_tweet_url}"
          DETWEET_LOG.warn "#{e.inspect}"
          retry
        end
        
        case twitter_response.status
        when 200
          @twitter_tweet_page_doc ||= Nokogiri::HTML(twitter_response.body)
        else
          self.mark_tweet_deleted!
        end
      rescue
        self.mark_tweet_deleted!
      end
      return @twitter_tweet_page_doc
    end
  end

  def mark_tweet_deleted!
    self.twitter_deleted = true
    @deleted_tweet = :true
    @twitter_tweet_page_doc = :false
  end
    
  def twitter_tweet_page_html
    return false if self.deleted_tweet? || !self.twitter_tweet_page_doc
    @twitter_tweet_page_html ||= self.twitter_tweet_page_doc.to_html 
  end
  
  def twitter_tweet_doc
    return false if self.deleted_tweet? || !self.twitter_tweet_page_doc
    @twitter_tweet_doc ||= (self.twitter_tweet_page_doc/"span.entry-content") if self.twitter_tweet_page_doc
  end
  
  def process_twitter_tweet_html
    return false if self.deleted_tweet? || !self.twitter_tweet_doc    
    self.twitter_tweet_html ||= self.twitter_tweet_doc.inner_html
  end
  
  def assign_from_person
    return unless self.from_twitter_user_name
    existing_author = Person.find_by_twitter_user_name(self.from_twitter_user_name)
    self.author = if existing_author
      if (existing_author.twitter_profile_image_url.blank? && !self.from_twitter_user_profile_image_url.blank?) || (!(existing_author.twitter_profile_image_url == self.from_twitter_user_profile_image_url) && !existing_author.twitter_profile_image_url.blank?)
        existing_author.update_attribute(:twitter_profile_image_url, self.from_twitter_user_profile_image_url)
      end
      existing_author
    else
      Person.create(:twitter_user_id => self.from_twitter_user_id, 
                    :twitter_user_name => self.from_twitter_user_name, 
                    :twitter_profile_image_url => self.from_twitter_user_profile_image_url)
    end
    if self.author
      self.from_twitter_user_name ||= self.author.twitter_user_name
      self.from_twitter_user_id ||= self.author.twitter_user_id
      self.from_twitter_user_profile_image_url ||= self.author.twitter_profile_image_url
    end     
  end
  
  def assign_to_person
    return unless self.to_twitter_user_name
    existing_receiver = Person.find_by_twitter_user_name(self.to_twitter_user_name)
    self.receiver = if existing_receiver
      existing_receiver
    else
      Person.create(:twitter_user_id => self.to_twitter_user_id, 
                    :twitter_user_name => self.to_twitter_user_name)
    end
    if self.receiver
      self.to_twitter_user_name ||= self.receiver.twitter_user_name
      self.to_twitter_user_id ||= self.receiver.twitter_user_id
    end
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






=begin  
  def self.positive_attitude
    condition_array  = [""]
    PositiveWords.each_with_index do |word, i|
      condition_array[0] += 'tweets.raw_tweet_text LIKE ?'
      condition_array.push("%#{word}%")
      condition_array[0] += ' OR ' unless i == PositiveWords.length-1
    end
    self.find(:all, :conditions => condition_array)
  end
=end

  # def self.negative_attitude
  #   condition_array  = [""]
  #   NegativeWords.each_with_index do |word, i|
  #     condition_array[0] += 'tweets.raw_tweet_text LIKE ?'
  #     condition_array.push("%#{word}%")
  #     condition_array[0] += ' OR ' unless i == NegativeWords.length-1
  #   end
  #   self.find(:all, :conditions => condition_array)
  # end
  
  # def self.trending_tweets
  #   # Of the Possible Trends, find which has the most tweets in the last X interval of time and select X# of them
  # end
  
  # named_scope :positive_attitude, :conditions => ['tweets.raw_tweet_text LIKE ? OR tweets.raw_tweet_text LIKE ? OR tweets.raw_tweet_text LIKE ? OR tweets.raw_tweet_text LIKE ? OR tweets.raw_tweet_text LIKE ? OR tweets.raw_tweet_text LIKE ? OR tweets.raw_tweet_text LIKE ? OR tweets.raw_tweet_text LIKE ?', '%happy%', '%good%', '%:)%', '%: )%', '%great%', '%fantastic%', '%positive%', '%love%']
  # 
  # named_scope :negative_attitude, :conditions => ['tweets.raw_tweet_text LIKE ? OR tweets.raw_tweet_text LIKE ? OR tweets.raw_tweet_text LIKE ? OR tweets.raw_tweet_text LIKE ? OR tweets.raw_tweet_text LIKE ? OR tweets.raw_tweet_text LIKE ? OR tweets.raw_tweet_text LIKE ? OR tweets.raw_tweet_text LIKE ?', '%happy%', '%good%', '%:)%', '%: )%', '%great%', '%fantastic%', '%positive%', '%love%']

  # 
  # begin
  #   twitter_request = Net::HTTP.new(self.twitter_tweet_page_uri.host, self.twitter_tweet_page_uri.port)
  #   # tweet_response = Net::HTTP.get_response(self.twitter_tweet_url)
  #   twitter_request.start do |http|
  #      begin
  #        twitter_response = http.request_get(self.twitter_tweet_url)
  #      rescue Timeout::Error => e      
  #        DETWEET_LOG.warn "...timed out trying to get #{self.twitter_tweet_url}"
  #        DETWEET_LOG.warn "#{e.inspect}"
  #        retry
  #      end
  #      case twitter_response
  #      when Net::HTTPSuccess
  #        @twitter_tweet_page_doc ||= Nokogiri::HTML(twitter_response.body)
  #      else
  #        self.mark_tweet_deleted!
  #      end
  #   end
  # rescue
  #   self.mark_tweet_deleted!
  # end
  # return @twitter_tweet_page_doc
  # twitter_request = Net::HTTP.new(uri_of_url.host, uri_of_url.port)
  # tweet_response = Net::HTTP.get_response(self.twitter_tweet_url)
  # twitter_request.start do |http|
  #   twitter_response = http.request_get(url)

  # # def self.most_positive_tweets(params = {})
  # #   # I should refactor this function to use a hash.
  # #   params[:hours] ||= 72
  # #   params[:limit] ||= 50
  # #  
  # #   # Find all tweets that contain positive words. 
  # #   condition_array  = [""]
  # #   PositiveWords.each_with_index do |word, i|
  # #     condition_array[0] += 'tweets.raw_tweet_text LIKE ?'
  # #     condition_array.push("%#{word}%")
  # #     condition_array[0] += ' OR ' unless i == PositiveWords.length-1
  # #   end
  # #   positive_tweets = self.find(:all, :conditions => condition_array)
  # # 
  # #   puts "Found #{positive_tweets.count} tweets that contain at least one positive word."
  # # 
  # #   # Extract tweets from the last X hours.
  # #   recent_positive_tweets = []
  # #   positive_tweets.each do |tweet|
  # #     recent_positive_tweets << [tweet, 0] if (params[:hours].hours.ago..Time.now) === tweet.tweeted_at
  # #   end
  # # 
  # #   puts "Of these #{positive_tweets.count}, #{recent_positive_tweets.count} are less than #{params[:hours]} hours old."
  # # 
  # #   # Frequencies.
  # #   recent_positive_tweets.each do |tweet|
  # #     next if tweet[0].processed_tweet_text.nil? # Prevent: "The error occurred while evaluating nil.split"     
  # #     tweet[0].processed_tweet_text.split.each do |word|
  # #       PositiveWords.each do |positive_word|
  # #         if word.downcase.include? positive_word.downcase # This might require some additional thought.
  # #           tweet[1] += 1
  # #           puts "Increasing the frequency count to #{tweet[1]} for tweet id ##{tweet[0].twitter_tweet_id}."
  # #         end
  # #       end
  # #     end
  # #     puts "Done with tweet id ##{tweet[0].twitter_tweet_id}.  It's frequency: #{tweet[1]}." 
  # #   end 
  # # 
  # #   # Sort by frequency in ascending order.
  # #   recent_positive_tweets = recent_positive_tweets.sort {|a,b|  a[1] <=> b[1]}
  # # 
  # #   recent_positive_tweets.reverse.first(params[:limit])
  # end
  
  # def self.trending_words(opts = {})
  #   opts[:age] ||= 6.hours
  #   opts[:trend_limit] ||= 10 # Number of trends calculated.
  #   opts[:tweet_limit] ||= 10 # Number of tweets per trend.
  #   
  #   # Find all tweets that contain trending words.
  #   condition_array  = ["("]
  #   TrendWords.each_with_index do |word, i|
  #     condition_array[0] += 'tweets.raw_tweet_text LIKE ?'
  #     condition_array.push("%#{word}%")
  #     condition_array[0] += ' OR ' unless i == TrendWords.length-1
  #   end
  #   condition_array[0] += ") AND tweeted_at >= ?"
  #   condition_array.push(Time.now.utc-opts[:age])
  # 
  #   trending_tweets = self.find(:all, :conditions => condition_array)    
  #   
  #   puts "Found #{trending_tweets.count} tweets that contain trending words."
  #   
  #   # # Extract tweets from the last X hours.
  #   # recent_trending_tweets = []
  #   # trending_tweets.each do |tweet|
  #   #   recent_trending_tweets << tweet if (opts[:age].hours.ago..Time.now) === tweet.tweeted_at
  #   # end  
  #   
  #   puts "Of these #{trending_tweets.count} tweets, #{trending_tweets.count} are less than #{opts[:age]/3600.to_i} hours old."
  #   puts "Counting the frequencies.  This might take a while."
  #   
  #   # Frequencies.
  #   frequencies = {}
  #   
  #   common_word_regex = /(#{COMMON_WORDS.collect{|w| "\s#{w}\s"}.join("|")})/i
  #   all_words = []  
  #   
  #   for tweet in trending_tweets
  #     raw_text = tweet.raw_tweet_text
  # 
  #     unless raw_text.blank?
  #       raw_text_without_periods = raw_text.gsub(".", "")
  # 
  #       raw_text_without_commas = raw_text_without_periods.gsub(",", " ")
  # 
  #       raw_text_without_question_marks = raw_text_without_commas.gsub("?", " ")
  # 
  #       raw_text_without_exclamation_marks = raw_text_without_question_marks.gsub("!", " ")
  # 
  #       raw_text_without_parenthesis = raw_text_without_exclamation_marks.gsub("(", " ").gsub(")", " ")
  # 
  #       raw_text_without_quotes = raw_text_without_parenthesis.gsub("\"", " ").gsub("'", " ")
  # 
  #       raw_text_without_punctuation = raw_text_without_quotes
  # 
  #       raw_text_without_common_words = " #{raw_text_without_punctuation} ".gsub(common_word_regex, " ") if raw_text_without_punctuation
  #     end
  #     all_words << raw_text_without_common_words.split unless raw_text_without_common_words.blank?
  #   end
  # 
  #   all_words.flatten!
  #   
  #   TrendWords.each do |trend_word|
  #     frequencies[trend_word.to_sym] = (all_words && trend_word).size
  #     # puts "Frequency of #{trend_word} = #{frequencies[trend_word.to_sym]}"
  #   end
  # 
  #   
  #   # raw_tweets_text = trending_tweets.map{|t| t.raw_tweet_text.downcase if t && !t.raw_tweet_text.blank?}.flatten.join(" ")
  #   # 
  #   # TrendWords.each do |trend_word|
  #   #   frequency = raw_tweets_text.match(/\s#{trend_word}\s/)
  #   #   if frequency
  #   #     raise frequency.inspect
  #   #   end
  #   # end
  #   
  #   # trending_tweets.each do |tweet|
  #   #   next if tweet.raw_tweet_text.nil? # Prevent: "The error occurred while evaluating nil.split"
  #   #   puts "Processing tweet id ##{tweet.twitter_tweet_id}."
  #   #   tweet.raw_tweet_text.split.each do |word| 
  #   #     TrendWords.each do |trend_word|
  #   #       if word.downcase.include? trend_word.downcase # This might require some additional thought.
  #   #         if frequencies[trend_word.to_sym]
  #   #           frequencies[trend_word.to_sym] += 1
  #   #           puts "Increasing the frequency count to #{frequencies[trend_word.to_sym]} for the trending word: #{trend_word}."
  #   #         else
  #   #           frequencies[trend_word.to_sym] = 1
  #   #         end
  #   #       end
  #   #     end
  #   #   end
  #   # end
  #   
  #   frequencies = frequencies.sort {|a,b| a[1]<=>b[1]}.reverse
  #   trending_words = frequencies.first(opts[:trend_limit]).collect { |data| data[0].to_s }
  #           
  #   puts "The trending words are: #{trending_words.join(', ')}."        
  #           
  #   trends = []
  #   trending_words.each do |trending_word|
  #     puts "Finding tweets for the trending word: #{trending_word}."
  #     selected_tweets = []
  #     trending_tweets.each do |tweet|
  #       next if tweet.raw_tweet_text.nil? # Prevent: "The error occurred while evaluating nil.split" 
  #       tweet.raw_tweet_text.split.each do |word|
  #         selected_tweets << tweet if word.downcase.include? trending_word
  #       end
  #     end
  #     # Add to array of trends.
  #     trends << {
  #       :keyword => trending_word,
  #       :tweets => selected_tweets.first(opts[:tweet_limit])
  #     }
  #   end
  # 
  #   trends.reverse
  # end

  # def self.mood(params = {})
  #   params[:hours] ||= 72
  #   params[:mood_limit] ||= 10
  #   params[:tweet_limit] ||= 10
  #   
  #   # Find all tweets that contain positive words. 
  #   condition_array  = [""]
  #   PositiveWords.each_with_index do |word, i|
  #     condition_array[0] += 'tweets.raw_tweet_text LIKE ?'
  #     condition_array.push("%#{word}%")
  #     condition_array[0] += ' OR ' unless i == PositiveWords.length-1
  #   end
  #   positive_tweets = self.find(:all, :conditions => condition_array)
  # 
  #   puts "Found #{positive_tweets.count} tweets that contain at least one positive word."    
  # 
  #   # Extract tweets from the last X hours.
  #   recent_positive_tweets = []
  #   positive_tweets.each do |tweet|
  #     recent_positive_tweets << tweet if (params[:hours].hours.ago..Time.now) === tweet.tweeted_at
  #   end
  # 
  #   puts "Of these #{positive_tweets.count}, #{recent_positive_tweets.count} are less than #{params[:hours]} hours old."
  #   
  #   # Frequencies.
  #   frequencies = {}
  #   recent_positive_tweets.each do |tweet|
  #     next if tweet.processed_tweet_text.nil?
  #     puts "Processing tweet id ##{tweet.twitter_tweet_id}."      
  #     tweet.processed_tweet_text.split.each do |word|
  #       PositiveWords.each do |positive_word|
  #         if word.downcase.include? positive_word.downcase
  #           if frequencies[positive_word.to_sym]
  #             frequencies[positive_word.to_sym] << tweet
  #             puts "Adding tweet id ##{tweet.twitter_tweet_id} to the array of tweets for the positive word: #{positive_word}."
  #           else
  #             frequencies[positive_word.to_sym] = []
  #           end
  #         end
  #       end
  #     end
  #   end  
  #   
  #   frequencies = frequencies.sort {|a,b| a[1].count<=>b[1].count} # Sort by frequency in ascending order.
  #   moods = frequencies.last(params[:mood_limit]).reverse
  #   moods.collect! { |pair| [pair.first.to_s, pair.last.first(params[:tweet_limit])] }
  #   
  #   moods
  # end
  # 
