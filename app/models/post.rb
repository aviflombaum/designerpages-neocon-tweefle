class Post
	include MongoMapper::Document	 
	
	  key :tumblr_id, Integer, :index => true # probably shouldn't be index, amirite?
	  # key :tumblr_id, Integer, :unique => true, :index => true  
	  key :post_id, Integer, :unique => true, :default => 1
	  
	  
	  key :type, String
	  
	  #key :url, String
	  #key :slug, String
	  
	  key :data, Hash
	  key :date_posted, Date
	    
	timestamps!
	
	  before_validation_on_create :increment_post_id	
	
	def self.create_from_tumblr(post)
	  self.create({
	      :tumblr_id => post["id"],
	      :type => post["type"],
	      :data => post,
	      :date_posted => DateTime.now	    
	  })
	end
	  
	  def increment_post_id
	    self.post_id = Post.count.zero? ? 1 : Post.last(:order => 'post_id ASC').post_id + 1   
	  end
end
