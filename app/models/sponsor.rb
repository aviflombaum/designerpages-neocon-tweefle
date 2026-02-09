class Sponsor < ActiveRecord::Base
  has_many :tweets
  
  def self.avatars
    begin
      find(:all, :select => "DISTINCT avatar").collect(&:avatar).uniq
    rescue
      []
    end
  end
  
  def choose_treatment
    t = self.treatment_ids.split(",")
    return t[rand(t.size)]
  end
end

# == Schema Info
# Schema version: 20090624034849
#
# Table name: sponsors
#
#  id                 :integer(4)      not null, primary key
#  avatar             :string(255)
#  name               :string(255)
#  treatment_ids      :string(255)
#  twitter_user_ids   :string(255)
#  twitter_user_names :string(255)
#  created_at         :datetime
#  updated_at         :datetime