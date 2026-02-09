class CreateHeartbeats < ActiveRecord::Migration
  def self.up
    create_table :heartbeats do |t|
      t.datetime :created_at
      t.string :screen_id
      t.text :vals
    end
    
    add_index :heartbeats, [:screen_id, :created_at], {:name => "heartbeats_screen_and_created"}
    
  end
  
  def self.down
    drop_table :heartbeats
  end
  
end