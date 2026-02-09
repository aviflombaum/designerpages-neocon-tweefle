namespace :seed do
  task :people => :environment do
    people = [
      {
        :status => Person::Trusted, 
        :twitter_user_id => 4069488, 
        :twitter_user_name =>"designerpages", 
        :twitter_profile_image_url=>"http://s3.amazonaws.com/twitter_production/profile_images/74220254/twitter_normal.jpg"
      },
      {
        :status => Person::Trusted,   
        :twitter_user_id => 19256968, 
        :twitter_user_name=>"IIDEX", 
        :twitter_profile_image_url=>"http://s3.amazonaws.com/twitter_production/profile_images/248653826/-1_normal.jpg"
      },
      {
        :status => Person::Trusted, 
        :twitter_user_id => 121891, 
        :twitter_user_name => "jacobslevin",  
        :twitter_profile_image_url => "http://s3.amazonaws.com/twitter_production/profile_images/46421522/IMG_0147_normal.JPG"
      },
      {
        :status => Person::Trusted, 
        :twitter_user_id => 96402, 
        :twitter_user_name => "aviflombaum", 
        :twitter_profile_image_url=>"http://s3.amazonaws.com/twitter_production/profile_images/73829466/376564-large_normal.png"
      },
      {
        :status => Person::Trusted, 
        :twitter_user_id => 7909126, 
        :twitter_user_name => "TheMohawkGroup", 
        :twitter_profile_image_url => "http://s3.amazonaws.com/twitter_production/profile_images/254797859/TMG_BUG_Gray_resaved_copy_normal.gif"
      },
      {
        :status => Person::Trusted, 
        :twitter_user_id => 2112944, 
        :twitter_user_name => "humanscale", 
        :twitter_profile_image_url=>"http://s3.amazonaws.com/twitter_production/profile_images/82272501/hs_cinto-009343_200_normal.jpg"
      },
      {
        :status => Person::Banned, 
        :twitter_user_id => 21265520, 
        :twitter_user_name => "MDCTabrasa", 
        :twitter_profile_image_url => "http://s3.amazonaws.com/twitter_production/profile_images/248502242/TabrasaStar_normal.jpg"
      }
    ]
    Person.delete_all
    Person.create(people)
  end
end