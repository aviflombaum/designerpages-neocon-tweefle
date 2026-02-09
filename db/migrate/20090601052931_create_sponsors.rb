class CreateSponsors < ActiveRecord::Migration
  def self.up
    create_table :sponsors do |t|
      t.string :name
      t.string :twitter_user_ids
      t.string  :twitter_user_names
      t.string :treatment_ids
      t.string :avatar
      t.timestamps
    end
  end

  def self.down
    drop_table :sponsors
  end
end
