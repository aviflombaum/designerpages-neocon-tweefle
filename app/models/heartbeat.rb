class Heartbeat < ActiveRecord::Base
  serialize :vals
end

# == Schema Info
# Schema version: 20090624034849
#
# Table name: heartbeats
#
#  id         :integer(4)      not null, primary key
#  screen_id  :string(255)
#  vals       :text
#  created_at :datetime