class Setting < ActiveRecord::Base
  serialize :values
  
  def self.trust_after_approved_tweets?
    s = find_by_name('trust_after_approved_tweets')
    if s && s.values[:count] && s.values[:count] > 0
      return s.values[:count]
    else
      return nil
    end
  end
  
  def self.ban_after_spam_tweets?
    s = find_by_name('ban_after_spam_tweets')
    if s && s.values[:count] && s.values[:count] > 0
      return s.values[:count]
    else
      return nil
    end
  end
end

# == Schema Info
# Schema version: 20090624034849
#
# Table name: settings
#
#  id         :integer(4)      not null, primary key
#  name       :string(255)
#  values     :text
#  created_at :datetime
#  updated_at :datetime