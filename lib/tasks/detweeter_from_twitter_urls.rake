require 'fastercsv'

task :detweeter_from_twitter_urls => :environment do
  twitter_url_csv_file = File.read(RAILS_ROOT + "/lib/tasks/seed/data/twitter_tweet_urls.csv")
  twitter_url_csv = FasterCSV.parse(twitter_url_csv_file, :headers => false)
  for row in twitter_url_csv
    url = row[0]
    Tweet.new_from_twitter_url(url)
  end
end