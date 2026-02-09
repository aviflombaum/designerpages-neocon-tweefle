class CreatePeople < ActiveRecord::Migration
  def self.up
    create_table :people do |t|
      t.column :twitter_user_id, :bigint
      t.string :twitter_user_name
      t.text :twitter_profile_image_url
      t.integer :sent_tweets_count, :default => 0
      t.integer :received_tweets_count, :default => 0
      t.integer :approved_tweets_count, :default => 0      
      t.integer :spam_tweets_count, :default => 0            
      t.integer :status, :default => 0 # Banned, Trusted, Unverified (default)
      t.timestamps
    end

    add_index :people, :twitter_user_id    
  end

  
  def self.down
    drop_table :people
  end
end
