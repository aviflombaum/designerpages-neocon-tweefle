class ImagesController < ApplicationController
  def destroy
    @image = TweetImage.find(params[:id]) if params[:tweet_id]

    set_flash :text => "#{@image.id} has been deleted." if @image.destroy
    
    respond_to do |f|
      f.js {render :json => flash}
      f.html {redirect_to :back || tweets_path}
    end
    
  end
  
  def create
    @tweet = Tweet.find(params[:tweet_id])
    @tweet.images.create(params[:tweet_image])
  end
end