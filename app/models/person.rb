class Person < ActiveRecord::Base
  Unverified = 0
  Trusted = 1
  Banned = 2
  
  StatusHash = {:unverified => Unverified, :trusted => Trusted, :banned => Banned}
  
  begin
    TrustAfterApprovedTweetsCount = Setting.trust_after_approved_tweets?
    BanAfterSpamTweetsCount = Setting.ban_after_spam_tweets?
  rescue
  end
  
  has_many :sent_tweets, :class_name => "Tweet", :foreign_key => :from_person_id
  has_many :received_tweets, :class_name => "Tweet", :foreign_key => :to_person_id

  named_scope :first_time_tweeple, :conditions => {:signed_up_via_dp => true}
  
  validates_uniqueness_of :twitter_user_name
  
  def self.find_leaders(opts = {})
    find(:all, :limit => (opts[:limit] || 5), :conditions => ["twitter_user_name NOT IN (?)", ['MDCTabrasa']], :order => "sent_tweets_count DESC")
  end

  def twitter_followers_count
    if twitter_profile_doc
      begin
        (twitter_profile_doc/"#follower_count").collect{|e| e.inner_text}.first.strip.gsub(",", "").to_i
      rescue
      end
    end
  end
  
  def check_signed_up_via_dp
    signed_up_via_dp_tweets = sent_tweets.find(:all, :order => "twitter_tweet_id ASC", :limit => 5).detect{|t| 
      unless t.raw_tweet_text.blank?
        t.raw_tweet_text.match(/designerpages|first|designer\spages|open|sent|signed/) 
      end
    }
    return signed_up_via_dp_tweets.blank? ? false : true
  end
  
  def self.followers_count
    Person.find_by_sql("SELECT SUM(followers_count) as total_followers_count FROM people").first.total_followers_count
  end

  def self.avg_followers_count
    Person.find_by_sql("SELECT AVG(followers_count) as avg_followers_count FROM people").first.avg_followers_count
  end
  
  def twitter_updates_count
    if twitter_profile_doc
      begin
        (twitter_profile_doc/"#update_count").collect{|e| e.inner_text}.first.strip.gsub(",", "").to_i
      rescue
      end
    end
  end

  def twitter_profile_uri
    @twitter_profile_uri ||= URI.parse(self.twitter_profile_url)
  end
  
  def twitter_profile_doc
    if @twitter_profile_doc == :false
      return false
    elsif @twitter_profile_doc
      return @twitter_profile_doc
    else
      begin
        patron_session = Patron::Session.new
        patron_session.headers['User-Agent'] = 'Mozilla/5.0'
        patron_session.connect_timeout = 10000
        patron_session.timeout = 100
        begin
          twitter_response = patron_session.get(self.twitter_profile_url)
        rescue Timeout::Error => e      
          DETWEET_LOG.warn "...timed out trying to get #{self.twitter_profile_url}"
          DETWEET_LOG.warn "#{e.inspect}"
          retry
        end

        case twitter_response.status
          when 200
            @twitter_profile_doc ||= Nokogiri::HTML(twitter_response.body)
          else
            @twitter_profile_doc = :false
        end
      rescue
      end
      return @twitter_profile_doc

      # begin
      #   twitter_request = Net::HTTP.new(self.twitter_profile_uri.host, self.twitter_profile_uri.port)
      #   # tweet_response = Net::HTTP.get_response(self.twitter_tweet_url)
      #   twitter_request.start do |http|
      #      begin
      #        twitter_response = http.request_get(self.twitter_profile_url)
      #      rescue Timeout::Error => e      
      #        DETWEET_LOG.warn "...timed out trying to get #{self.twitter_profile_url}"
      #        DETWEET_LOG.warn "#{e.inspect}"
      #        retry
      #      end
      #      case twitter_response
      #      when Net::HTTPSuccess
      #        @twitter_profile_doc ||= Nokogiri::HTML(twitter_response.body)
      #      else
      #        @twitter_profile_doc = :false
      #      end
      #   end
      # rescue
      # end
      # return @twitter_profile_doc
    end
  end
  
  def latest_tweet
    sent_tweets.find(:all, :limit => 1, :order => "twitter_tweet_id DESC").first
  end
  
  def self.update_tweet_counts(tweet)
    case tweet.status_was
    when Tweet::Unmoderated    
      tweet.author.increment(:sent_tweets_count) and tweet.author.save
      tweet.receiver.increment(:received_tweets_count) and tweet.receiver.save if tweet.receiver
      case tweet.status
        when Tweet::Approved
          tweet.author.increment(:approved_tweets_count)
        when Tweet::Spam
          tweet.author.increment(:spam_tweets_count)
      end
    when Tweet::Approved
      tweet.author.decrement(:approved_tweets_count)
      tweet.author.increment(:spam_tweets_count) if tweet.status == Tweet::Spam
    when Tweet::Spam
      tweet.author.decrement(:spam_tweets_count)
      tweet.author.increment(:approved_tweets_count) if tweet.status == Tweet::Approved
    end
  end
  
  def unverified?
    return true if self.status == Person::Unverified
  end
  
  def trusted?
    return true if self.status == Person::Trusted
  end
  
  def banned?
    return true if self.status == Person::Banned
  end
  
  def status_text
    StatusHash.invert[self.status].to_s
  end
  
  def twitter_profile_url
    "http://twitter.com/#{self.twitter_user_name}"
  end
  
  def to_hash
    person_hash = self.attributes
    return person_hash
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