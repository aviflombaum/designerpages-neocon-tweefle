class TwitterLog < Logger
  def format_message(severity, timestamp, progname, msg)
    "#{timestamp.to_formatted_s(:db)} #{severity} #{msg}\n" 
  end 
end

log_path = Rails.root.join("log/detweeter/detweeter.#{Rails.env}.log")
log_path.dirname.mkpath

DETWEET_LOG = TwitterLog.new(log_path, 100, 4096000)