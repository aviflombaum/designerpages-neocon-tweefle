class AddOriginalUrlToTweetImages < ActiveRecord::Migration
  def self.up
    add_column :tweet_images, :original_url, :text
  end

  def self.down
  end
end
