class RenameColumnTumbledToTumbledAt < ActiveRecord::Migration
  def self.up
    rename_column :tweets, :tumbled, :tumbled_at
  end

  def self.down
    rename_column :tweets, :tumbled_at, :tumbled
  end
end
