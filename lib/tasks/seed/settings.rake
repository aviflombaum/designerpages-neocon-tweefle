# namespace :db do
  namespace :seed do
    task :settings => :environment do
      settings = [
        {
          :name => 'twitter_search_params',
          :values => {:rpp => '100',
            :queries => [
              "neocon11 OR \"neocon 2011\" OR from:neocon OR @neocon OR neocon2011",
              "neocon AND design",
              "neocon AND chicago",
              "neocon AND 2011",
              "neocon AND 11",
              "neocon AND furniture",
              "neocon AND contract"
            ]
          }
        },
        {
          :name => "trust_after_approved_tweets",
          :values => {:count => 5}
        },
        {
          :name => "ban_after_spam_tweets",
          :values => {:count => 7}
        },
        {
          :name => 'twitter_usernames_for_favorites',
          :values => ['neocon', 'designerpages', 'aviflombaum', 'jenniferrector', 'jacobslevin', 'contractmag']
        },
        {
          :name => 'expedite_tweets_for',
          :values => 30.minutes
        },
        {
          :name => 'default_trend_age',
          :values => 24.hours
        },
        {
          :name => 'default_stream_age',
          :values => 1.hour
        },
        {
          :name => 'canned_tweet_percentage',
          :values => 10
        },
        {
          :name => 'important_tweet_percentage',
          :values => 20
        },
        {
          :name => 'required_pulse',
          :values => 5.minutes
        },
        {
          :name => 'check_screens',
          :values => ['lobby', 'mediawall', 'wells', 'walkway', 'press']
        },
        {
          :name => 'monitor_heartbeat',
          :values => false
        }        
      ]
      Setting.delete_all
      # ActiveRecord::Base.connection.execute("TRUNCATE TABLE settings")
      Setting.create(settings)  
    end
  end
# end