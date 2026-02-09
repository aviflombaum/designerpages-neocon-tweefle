class TweetsController < ApplicationController
  # before_filter :authenticate
  
  def search
    params[:page] ||= 1
    params[:per_page] = params[:limit] || 30
        
    if params[:type] == "tweet"
      @tweets = Tweet.unmoderated.paginate(:all, :per_page => params[:per_page], :order => "twitter_tweet_id ASC", :include => [:author, :images], :page => params[:page], :conditions => ['raw_tweet_text LIKE ? ', '%' + params[:q] + '%'])
    else
      @tweets = Tweet.unmoderated.paginate(:all, :per_page => params[:per_page], :order => "twitter_tweet_id ASC", :include => [:author, :images], :page => params[:page], :conditions => ['from_twitter_user_name LIKE ? ', '%' + params[:q] + '%'])      
    end

    @sponsors = Sponsor.find(:all)
    @treatments = Treatment.find(:all)
    @avatars = Tweet::AllAvatars
    
    render :layout => 'moderate'    
  end
  
  def moderate
    params[:page] ||= 1
    params[:per_page] = params[:limit] || 30
    
    @tweets = Tweet.unmoderated.paginate(:all, :per_page => params[:per_page], :order => "twitter_tweet_id ASC", :include => [:author, :images], :page => params[:page])
    # @tweets = Tweet.find(:all, :limit => 20, :order => "tweeted_at ASC", :include => [:author, :images], :conditions => {:from_twitter_user_name => 'designerpages'}) # ,

    @sponsors = Sponsor.find(:all)
    @treatments = Treatment.find(:all)
    @avatars = Tweet::AllAvatars
    
    render :layout => 'moderate'
  end
  
  def moderate_canned
    params[:page] ||= 1
    params[:per_page] = params[:limit] || 30
    
    @tweets = Tweet.paginate(:all, :per_page => params[:per_page], :order => "twitter_tweet_id ASC", :include => [:author, :images], :page => params[:page],
    :conditions => ["tweets.status IN (?)", [Tweet::Canned, Tweet::Important, Tweet::Expedite]])
    # @tweets = Tweet.find(:all, :limit => 20, :order => "tweeted_at ASC", :include => [:author, :images], :conditions => {:from_twitter_user_name => 'designerpages'}) # ,

    @sponsors = Sponsor.find(:all)
    @treatments = Treatment.find(:all)
    @avatars = Tweet::AllAvatars    
    
    render :layout => 'moderate'
  end  
  
  def update
    @tweet = Tweet.find(params[:id])
    @tweet.update_attributes(params[:tweet])
    
    set_flash :text => "#{@tweet.id} has been updated."
    
    actions = {:remove => request.referer.include?('moderate') ? true : false}
    @sponsors = Sponsor.find(:all)
    @treatments = Treatment.find(:all)
    @avatars = Tweet::AllAvatars
    
    flash.merge!(:tweet => @tweet.to_hash,
    :moderate_tweet_html => render_to_string(:partial => 'tweets/moderate_tweet', :locals => {:tweet => @tweet}), :actions => actions)
    
    
    # if request.
    respond_to do |f|
      f.js {render :json => flash}
      f.html {redirect_to :back || tweets_path}
    end
  end
  
  def tumblr
    @tweet = Tweet.find(params[:id])

    #request = Tumblr.new('your-tumblr-email@example.com', 'your-tumblr-password').post({
    request = Tumblr.new('your-tumblr-email@example.com', 'your-tumblr-password').post({
      :type => 'quote', 
      :quote => @tweet.processed_tweet_text, 
      :source => @tweet.from_twitter_user_name
    })
    request.perform do |response|
        if response.success?
            puts response.body  # Returns the new post's id.
            @tweet.tumbled_at = DateTime.now
            @tweet.save
        else
            puts "Something went wrong: #{response.code} #{response.message}"
        end
    end    
    
    flash.merge!(:tweet => @tweet.to_hash)
               
    # if request.
    respond_to do |f|
      f.js {render :json => flash}
      f.html {redirect_to :back || tweets_path}
    end    
  end
  
  def index
    params[:page] ||= 1
    params[:per_page] = params[:limit] || 30
    
    @tweets = Tweet.paginate(:all, :limit => params[:limit], :per_page => params[:per_page], :order => "twitter_tweet_id DESC", :include => [:author, :images], :page => params[:page])
    
    @sponsors = Sponsor.find(:all)
    @treatments = Treatment.find(:all)
    @avatars = Tweet::AllAvatars    
    
    render :template => 'tweets/moderate', :layout => 'moderate'
  end
  
  private
  
  def authenticate
    authenticate_or_request_with_http_basic do |username, password|
      username == "admin" && password == "change-me"
    end
  end
end