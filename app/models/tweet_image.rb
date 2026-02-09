class TweetImage < ActiveRecord::Base
  Thumbnails = {
    :thumb => '53x64', 
    :thumb_cropped => '53x64!',
    :default => '150x130',
    :default_cropped => '150x130!',
    :big => '450x390', 
    :big_cropped => '450x390!',
    :huge => '500x281',
    :huge_cropped => '500x281!',
    :stream => '717x454',
    :stream_cropped => '717x454!' 
  }
  
  has_attachment :storage => (case Rails.env
                  when 'production'
                    :s3
                  else
                    :file_system
                  end),
                 :thumbnails => TweetImage::Thumbnails,
                 :max_size => 75.megabytes,
                 :processor => "ImageScience"  
                 
  validates_as_attachment
  
  belongs_to :tweet

  named_scope :parents, :conditions => {:parent_id => nil}
  
  def public_default_cropped_url
    self.public_filename(:default_cropped).to_s
  end
  
end

# == Schema Info
# Schema version: 20090624034849
#
# Table name: tweet_images
#
#  id           :integer(4)      not null, primary key
#  parent_id    :integer(4)
#  tweet_id     :integer(4)
#  content_type :string(255)
#  filename     :string(255)
#  height       :integer(4)
#  size         :integer(4)
#  thumbnail    :string(255)
#  width        :integer(4)
#  created_at   :datetime
#  updated_at   :datetime