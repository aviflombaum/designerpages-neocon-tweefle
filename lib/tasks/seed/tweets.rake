namespace :seed do
  task :tweets => :environment do
    tweets = [
      {
        :id => 2161631591,
        :text => "We hope you're enjoying #NeoCon11. Visit us at Designer Pages HQ, Booth 7-3094B, to learn more.", 
        :to_user=>nil, 
        :from_user=>"designerpages", 
        :iso_language_code=>"en", 
        :from_user_id=>4069488, 
        :profile_image_url=>"http://s3.amazonaws.com/twitter_production/profile_images/260980675/twitter_bigger_normal.gif", 
        :created_at=>"Sun, 14 Jun 2009 04:06:44 UTC +00:00", :id=>2161631591, 
        :to_user_id=>nil
      }
    ]
    tweets.each{|t| Tweet.new_from_twitter_json(t)}
  end
end