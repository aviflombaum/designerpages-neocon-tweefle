class StreamController < ApplicationController
  
  def index
    params[:screen_id] ||= 'web'
    
    if params[:screen_id] == 'widget'
      params[:limit] ||= 20
      params[:screen_id] ||= 'default'

      @tweets = Tweet.stream(params)

      render :template => 'stream/widget', :layout => false
    elsif params[:screen_id] == 'web'
      render :template => 'stream/web', :layout => false
    else 
      render :template => 'stream/flash', :layout => false
    end

    # @tweets = Tweet.find(:all, :limit => 20)
    # raise params[:screen_id].inspect
    # respond_to do |f|
    #   f.js {render :json => @tweets}
    #   f.html {render}
    # end
  end
  
  def show
    params[:type] ||= "trend" 
    params[:trend_limit] ||= 3
    params[:tweet_limit] ||= 20
    
    @all_content = []
    
    case params[:type]
      when "trend"
        # Find X number of trends.
        
        #trends = Post.find_by_type("trend", :order => "created_at DESC", :limit => params[:trend_limit])
        trends = Post.all(:conditions => {:type => "trend"}, :order => "created_at DESC", :limit => params[:trend_limit])
        
        # Store each trend and its associated tweets in @all_content.
        trends.each do |trend|
          @all_content << {
            :type => "trend",
            :keyword => trend[:data][:keyword],
            :tweets => trend[:data][:tweets].first(params[:tweet_limit])
          }
        end
      when "mood"
        moods = Post.all(:conditions => {:type => "mood"}, :order => "created_at DESC", :limit => params[:trend_limit])
        
        moods.each do |mood|
          @all_content << {
            :type => "mood",
            :mood => mood[:data][:mood],
            :tweets => mood[:data][:tweets]
          }
        end  
      end

=begin    
    respond_to do |format|
      format.js {
        render :json => {
          :type => params[:type], :html => render_to_string(:template => 'stream/show', :layout => false)
        }
      }
=end

    render :json => {:type => params[:type], :html => render_to_string(:template => 'stream/show', :layout => false)}
        
  end
  
  def vertical
    @tweets = Tweet.find(:all, :limit => 20)
    render :layout => 'vertical'

  end
    
  def feed
    params[:limit] ||= 20
    params[:screen_id] ||= 'default'

    params[:last_twitter_tweet_id] = nil if params[:last_twitter_tweet_id].blank?

    @tweets = Tweet.stream(params)
    
  
    #update heartbeats
    if Setting.find_by_name('check_screens').values.include?(params[:screen_id])
    # unless params[:screen_id] == "default" || params[:screen_id] == "widget"
      Rails.logger.debug "in update heartbeats..."
      heartbeat_values = { :params => params, :tweet => @tweets.collect(&:id) }
      heartbeat = Heartbeat.new(:screen_id => params[:screen_id], :created_at => Time.now.utc, :vals => heartbeat_values)
      heartbeat.save
    end
  
    respond_to do |f|
      f.js {
        render :json => @tweets.to_json(:except => [:created_at, :from_person_id, :destination_urls, 
                                              :from_twitter_user_id, :inline_image_urls,
                                              :iso_language_code, :moderator_id, :raw_tweet_text,
                                              :to_person_id, :to_twitter_user_name, :to_twitter_user_id,
                                              :twitter_deleted, :twitter_tweet_html, :updated_at, :urls, 
                                              :sponsor_id, :treatment_id, :status, :twitter_tweet_id], 
                                              :include => {
                                                :sponsor => {:only => :name}, 
                                                :treatment => {:only => :name} ,
                                                :images => {:methods => :public_default_cropped_url, :only => :public_default_cropped_url}
                                              })
      }
      f.xml {render :xml => @tweets.to_xml(:except => [
                                              :created_at, :from_person_id, :id, :status, :sponsor_id, :expedited_at,
                                              :iso_language_code, :moderator_id, :raw_tweet_text, :treatment_id,
                                              :to_person_id, :to_twitter_user_name, :to_twitter_user_id, :from_twitter_user_id,
                                              :twitter_deleted, :twitter_tweet_html, :updated_at, :urls ], 
                                           :include => {
                                              :sponsor => {:only => :name}, 
                                              :treatment => {:only => :name} ,
                                              :images => {:methods => :public_default_cropped_url, :only => :public_default_cropped_url}
                                              })
      }
    end                                        
  end
end
