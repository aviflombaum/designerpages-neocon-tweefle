class LiveController < ApplicationController

  def index
    render :layout => false
  end

  def posts
    render :layout => false
  end
end