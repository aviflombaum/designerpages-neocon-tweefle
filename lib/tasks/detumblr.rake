desc "Pull posts from Tumblr and store them in MongoDB."
task :detumblr => :environment do
  TumblrParty.posts()
end