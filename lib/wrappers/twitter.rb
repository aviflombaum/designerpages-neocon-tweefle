class Twitter
  include HTTParty
  format :json
  
  class << self
    def search(query_params)
      # search?q=&ands=&phrase=&ors=&nots=&tag=neocon09&lang=en&from=&to=&ref=&near=&within=15&units=mi&since=&until=&rpp=50
      begin
        get('http://search.twitter.com/search.json', :query => query_params)
      rescue => e
        puts "Error loading: #{query_params.inspect} \n #{e.inspect} \n"
      end
    end
    def favorites(username)
      begin
        get("http://twitter.com/#{username}/favorites?format=json")
      rescue => e
        puts "Error loading favorites from: #{username} \n #{e.inspect} \n"
      end
    end
  end
end