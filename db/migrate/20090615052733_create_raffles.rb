class CreateRaffles < ActiveRecord::Migration
  def self.up
    create_table :raffles do |t|
      t.string :name
      t.datetime :start_time
      t.datetime :end_time
      t.integer :tweets_count
      t.integer :people_count
      t.string :prize
      t.timestamps
    end
  end

  def self.down
    drop_table :raffles
  end
end
