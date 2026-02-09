class AddTumbledToTweets < ActiveRecord::Migration
  def self.up
    add_column :tweets, :tumbled, :datetime
  end

  def self.down
    remove_column :tweets, :tumbled
  end
end
