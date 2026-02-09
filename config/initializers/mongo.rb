class MongoLog < Logger
  def format_message(severity, timestamp, progname, msg)
    "#{timestamp.to_formatted_s(:db)} #{severity} #{msg}\n" 
  end 
end

log_path = Rails.root.join("log/mongo.#{Rails.env}.log")
log_path.dirname.mkpath

MONGO_LOG = MongoLog.new(log_path, 100, 4096000)

MongoMapper.connection = MONGO_SERVER = case Rails.env
  when "production"
    Mongo::Connection.new('mongo.example.com', 27017, {:logger => MONGO_LOG})
  else
    Mongo::Connection.new('localhost', 27017, {:logger => MONGO_LOG})
end

MongoMapper.database = "tweefle-#{Rails.env}"

if defined?(PhusionPassenger)
  PhusionPassenger.on_event(:starting_worker_process) do |forked|
    MongoMapper.connection.connect if forked
  end
end