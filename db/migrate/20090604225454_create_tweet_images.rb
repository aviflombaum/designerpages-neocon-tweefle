class CreateTweetImages < ActiveRecord::Migration
  def self.up
    create_table :tweet_images do |t|
      t.integer :size
      t.string  :content_type
      t.string  :filename
      t.integer :height
      t.integer :width
      t.integer :parent_id
      t.string :thumbnail
      t.integer :tweet_id
      t.timestamps
    end
  end

  def self.down
    drop_table :tweet_images
  end
end
