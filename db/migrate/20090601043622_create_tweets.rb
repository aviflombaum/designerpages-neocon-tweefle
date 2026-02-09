class CreateTweets < ActiveRecord::Migration
  def self.up
    create_table :tweets do |t|
      t.column :twitter_tweet_id, :bigint, :null => false # Corresponds to the twitter id.
      t.boolean :twitter_deleted, :default => false
      t.string :iso_language_code # Langauge Code
      t.column :to_twitter_user_id, :bigint # The ID of the user on twitter that this tweet was sent to.
      t.column :from_twitter_user_id, :bigint # The ID of the user on twitter that sent this tweet.
      t.string :to_twitter_user_name # The name of the user on twitter that this tweet was sent to.
      t.string :from_twitter_user_name # The name of the user on twitter that sent this tweet.
      t.text :from_twitter_user_profile_image_url # Avatar URL for the person who sent the tweet. Should validate image extension if not, assign one of the defaults.
      t.text :raw_tweet_text # The raw text of the tweet.
      t.text :processed_tweet_text # The filtered and formatted version of the tweet.
      t.text :twitter_tweet_html # Tweet HTML
      t.datetime :tweeted_at # The time the tweet was sent.
      t.string :avatar, :length => 100, :default => 'default', :null => false # Which person avatar to use
      t.integer :status, :default => 0, :null => false # New, Approved, Deleted, Spam, defaults to New
      t.integer :treatment_id # The id of the treatment to use, defaults to the blue balloon.
      t.integer :sponsor_id # The sponsor of the tweet. Somewhat corresponds to the treatment, defaults to null.
      t.text :urls # A raw text field with comma-separated URLS parsed from the tweet
      t.text :destination_urls # A raw text field, also comma-separated, of the actual urls (should follow and find tinyurl, ping.fm, all the url shortners)
      t.text :inline_image_urls # A raw text field, also comma-separated, of all the urls that are of images (filters from flickr, tweetpic)
      t.integer :moderator_id # FK to the User that moderated this tweet, defaults to null.
      t.integer :from_person_id # FK to the Person that sent this tweet, a local copy of their account.
      t.integer :to_person_id # FK to the Person that this tweet was sent too, referencing the local copy of their account in the peoples table.
      t.datetime :expedited_at
      t.timestamps
    end
    
    add_index :tweets, :twitter_tweet_id
    add_index :tweets, :status
    add_index :tweets, :tweeted_at  
  end


  def self.down
    drop_table :tweets
  end
end
