class PersonObserver < ActiveRecord::Observer
  def before_update(person)
    unless person.status_changed?
      if person.unverified? && Person::TrustAfterApprovedTweetsCount && person.approved_tweets_count >= Person::TrustAfterApprovedTweetsCount
        person.status = Person::Trusted
      end
      if person.unverified? && !person.banned? && Person::BanAfterSpamTweetsCount && person.spam_tweets_count >= Person::BanAfterSpamTweetsCount
        person.status = Person::Banned
      end
    end
    
    if person.status_changed?
      case person.status
        when Person::Trusted
          person.sent_tweets.unapproved.each{|t| t.update_attributes(:status => Tweet::Approved)}
        when Person::Banned
          person.sent_tweets.new_or_approved.each{|t| t.update_attributes(:status => Tweet::Banned)}          
      end
    end    
  end
end