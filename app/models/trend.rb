class Trend
	include MongoMapper::Document	 
	  key :trend_id, Integer, :index => true, :unique => true
	  key :topic, Symbol, :index => true
	  key :trending_word_count, Integer, :index => true
	  key :tweets, Array
	  key :age, Integer
	  key :started_at, Time, :index => true
	  key :ended_at, Time, :index => true
	  key :tweets_count, Integer, :index => true, :default => 0
	  key :displayed_count, Integer, :index => true, :default => 0
	  key :sidebar, String
	  # 
	  timestamps!
	
	  before_validation_on_create :increment_trend_id	
	
	  
	  def increment_trend_id
	    self.trend_id = Trend.count.zero? ? 1 : Trend.last(:order => 'trend_id ASC').trend_id + 1   
	   end
end