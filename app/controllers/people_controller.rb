class PeopleController < ApplicationController
  
  def index
    params[:page] ||= 1
    params[:per_page] = params[:limit] || 30
        
    @people = Person.paginate(:all, :per_page => params[:per_page], :page => params[:page], :order => "twitter_user_id ASC")
    render :layout => 'moderate'
  end
  
  def update
    @person = Person.find(params[:id])
    @person.update_attributes(params[:person])
    
    set_flash :text => "#{@person.twitter_user_name} has been updated."
      
    flash.merge!(:person => @person.to_hash) if request.referer.include?('moderate')
        
    respond_to do |f|
      f.js {render :json => flash}
      f.html {redirect_to :back || person_path(@person)}
    end
    
  end
  
  def show
    params[:page] ||= 1
    params[:per_page] = params[:limit] || 30

    @person = Person.find(params[:id])
    @tweets = @person.sent_tweets.paginate(:all, :per_page => params[:per_page], :order => "twitter_tweet_id ASC", :include => [:author, :images, :sponsor, :treatment], :page => params[:page])

    @sponsors = Sponsor.find(:all)
    @treatments = Treatment.find(:all)
    @avatars = Tweet::AllAvatars
    
    respond_to do |format|
      format.html {render :template => 'tweets/moderate', :layout => 'moderate'}
      format.csv {render :text => export_to_csv(@person, @tweets)}
    end

  end
  
  private 

    def export_to_csv(person, tweets)
      csv_string = FasterCSV.generate(:force_quotes => true) do |csv|
        csv << ["Tweets from #{person.twitter_user_name}"]
        csv << ["to", "tweet", "time", "links"]
        tweets.each do |t|
          csv << [t.to_twitter_user_name, t.processed_tweet_text, t.created_at ,t.destination_urls]
        end
      end
    end
end
