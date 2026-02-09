class Raffle < ActiveRecord::Base
end

# == Schema Info
# Schema version: 20090624034849
#
# Table name: raffles
#
#  id           :integer(4)      not null, primary key
#  end_time     :datetime
#  name         :string(255)
#  people_count :integer(4)
#  prize        :string(255)
#  start_time   :datetime
#  tweets_count :integer(4)
#  created_at   :datetime
#  updated_at   :datetime