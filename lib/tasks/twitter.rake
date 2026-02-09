namespace :twitter do

  task :update => :environment do
    @people = Person.find(:all)
    Rake::Task['twitter:signed_up_via_dp'].invoke()        
    Rake::Task['twitter:followers_count'].invoke()    
    Rake::Task['twitter:updates_count'].invoke()        
    @people.each(&:save)
  end

  task :followers_count => :environment do
    @people.each do |person|
      person.followers_count = person.twitter_followers_count
    end
  end

  task :updates_count => :environment do
    @people.each do |person|
      person.updates_count = person.twitter_updates_count
    end
  end
  
  task :signed_up_via_dp => :environment do
    @people.each do |person|
      person.signed_up_via_dp = person.check_signed_up_via_dp
    end
  end
end