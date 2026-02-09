class HeartbeatController < ApplicationController
  def index
    params[:page] ||= 1
    @heartbeats = Heartbeat.paginate(:all, :per_page => 100, :order => "created_at DESC", :limit => 500, :page => params[:page])
  end
end