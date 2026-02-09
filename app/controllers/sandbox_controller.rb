class SandboxController < ApplicationController
  layout false
  
  def live
  end
  
  def widget
  end
  
  def tweets
    params[:limit] ||= 12
    params[:screen_id] ||= 'default'
    params[:start] ||= false
    
    params[:last_twitter_tweet_id] = nil if params[:last_twitter_tweet_id].blank? || params[:last_twitter_tweet_id].match(/^trend/)
    
    trend_age = (Time.now.utc - Setting.find_by_name('default_trend_age').values)
    
    @tweets = Tweet.stream(params)
    
    @trends = Trend.all(:conditions => {
      :tweets_count => {'$gte' => 3},
      :displayed_count => {'$lte' => 50} 
    }, :order => 'displayed_count ASC, tweets_count DESC, started_at DESC', :limit => 6)
        
    #update heartbeats
    if Setting.find_by_name('check_screens').values.include?(params[:screen_id].to_s)
    # unless params[:screen_id] == "default" || params[:screen_id] == "widget"
      Rails.logger.debug "in update heartbeats..."
      heartbeat_values = { :params => params, :tweet => @tweets.collect(&:id) }
      heartbeat = Heartbeat.new(:screen_id => params[:screen_id], :created_at => Time.now.utc, :vals => heartbeat_values)
      heartbeat.save
    end
    
    trends_html = @trends.map{|t| render_to_string(:partial => 'sandbox/cards/trend', :locals => {:trend => t})}
    tweets_html = @tweets.map{|t| render_to_string(:partial => 'sandbox/cards/tweet', :locals => {:tweet => t})}
    
    if @trends[0]
      @trends[0].displayed_count += 1
      @trends[0].save
      tweets_html.insert(0, trends_html[0])
    end
    
    if @trends[2]
      @trends[2].displayed_count += 1
      @trends[2].save
      tweets_html.insert((tweets_html.length/2).to_i, trends_html[2])
    end

    if @trends[4]
      @trends[4].displayed_count += 1
      @trends[4].save
      tweets_html.insert((tweets_html.length).to_i, trends_html[4])
    end

    # raise [@trends.size.inspect, @tweets.size.inspect, tweets_html.size.inspect].inspect
    
    render :json => {:tweets_html => tweets_html, :trends => [@trends.collect{|t| t.sidebar.to_s}].flatten.uniq}
  end

  def tweets_old
    params[:limit] ||= 12
    params[:screen_id] ||= 'default'
    params[:start] ||= false
    
    params[:last_twitter_tweet_id] = nil if params[:last_twitter_tweet_id].blank?
    
    trend_age = (Time.now.utc - Setting.find_by_name('default_trend_age').values)
    
    @tweets = Tweet.stream(params)
    
    @trends = Trend.all(:conditions => {
      :tweets_count => {'$gte' => 3},
      :displayed_count => {'$lte' => 50} 
    }, :order => 'displayed_count ASC, tweets_count DESC, started_at DESC', :limit => 6)
        
    #update heartbeats
    if Setting.find_by_name('check_screens').values.include?(params[:screen_id].to_s)
    # unless params[:screen_id] == "default" || params[:screen_id] == "widget"
      Rails.logger.debug "in update heartbeats..."
      heartbeat_values = { :params => params, :tweet => @tweets.collect(&:id) }
      heartbeat = Heartbeat.new(:screen_id => params[:screen_id], :created_at => Time.now.utc, :vals => heartbeat_values)
      heartbeat.save
    end
    
    trends_html = @trends.map{|t| render_to_string(:partial => 'sandbox/cards_old/trend', :locals => {:trend => t})}
    tweets_html = @tweets.map{|t| render_to_string(:partial => 'sandbox/cards_old/tweet', :locals => {:tweet => t})}
    
    if @trends[0]
      @trends[0].displayed_count += 1
      @trends[0].save
      tweets_html.insert(0, trends_html[0])
    end
    
    if @trends[2]
      @trends[2].displayed_count += 1
      @trends[2].save
      tweets_html.insert((tweets_html.length/2).to_i, trends_html[2])
    end

    if @trends[4]
      @trends[4].displayed_count += 1
      @trends[4].save
      tweets_html.insert((tweets_html.length).to_i, trends_html[4])
    end

    # raise [@trends.size.inspect, @tweets.size.inspect, tweets_html.size.inspect].inspect
    
    render :json => {:tweets_html => tweets_html, :trends => [@trends.collect{|t| t.sidebar.to_s}].flatten.uniq}
  end

	def neocon_11_demo
		render :template => 'sandbox/neocon-11-demo', :layout => false
	end

	def neocon_11
		render :template => 'sandbox/neocon-11', :layout => false
	end

	def neocon_11_full
		render :template => 'sandbox/neocon-11-full', :layout => false
	end
end