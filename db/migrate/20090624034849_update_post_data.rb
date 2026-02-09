class UpdatePostData < ActiveRecord::Migration
  def self.up
    add_column :people, :followers_count, :integer, :default => 0
    add_column :people, :updates_count, :integer, :default => 0   
    add_column :people, :signed_up_via_dp, :boolean, :default => false 
  end

  def self.down
    remove_column :people, :followers_count
    remove_column :people, :updates_count
  end
end
