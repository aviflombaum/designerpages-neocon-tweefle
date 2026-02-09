desc "Check heartbeat of our screens"
require 'rubygems'
require 'active_support'
require 'sailthru'
task :check_pulse => :environment do
  screens = Setting.find_by_name("check_screens")
  monitor = Setting.find_by_name("monitor_heartbeat")
  if monitor.values == "1"
    sailthru = TriggermailClient.new
    shoulda_beat_by = Time.now.utc - 5.minutes
    recipients = ["ops@example.com"]
    screens.values.each do |screen_id|
      tokens = {}
      tokens["screen_id"] = screen_id
      tokens["heartbeat"] = shoulda_beat_by.to_s
      last_heartbeat = Heartbeat.find_by_screen_id(screen_id, :conditions => ["created_at > ?", shoulda_beat_by])
      unless last_heartbeat
        recipients.each do |recipient|
          sailthru.send("neocon_down_screen", recipient, tokens, {})
        end
      end
    end
  end
end