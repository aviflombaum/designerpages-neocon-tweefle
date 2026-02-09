require 'net/http'
require 'uri'
  
class TumblrParty
  include HTTParty
  format :xml
  
  class << self
    def posts(params = {})      
      response = get('http://live.neocon.com/api/read')
      total_posts = response['tumblr']['posts']['total'].to_i          
      pages = (total_posts.to_f / 50.0).ceil
            
      (0...pages).each do |i|
        params[:start] ||= i * 50
        params[:num] ||= 50      
                  
        response = get('http://live.neocon.com/api/read', :query => params)
        posts = response["tumblr"]["posts"]["post"]
                
        posts.each do |post|
          puts "Creating post from Tumble ##{post["id"]}."
          Post.create_from_tumblr(post)
        end
      end
    end
  end
end