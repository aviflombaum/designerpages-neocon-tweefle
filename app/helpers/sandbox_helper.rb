module SandboxHelper
  def clean_tweet_text(tweet)
    # remove urls
    urls_to_remove = tweet.all_urls
    text_without_urls = tweet.processed_tweet_text
    for url in urls_to_remove.sort_by{|u| u.length}.reverse # get the biggest ones out first
      text_without_urls.gsub!(url.strip, "")
    end
    # # remove hashtags
    # ["#neocon10", "#neocon2010"].each do |hashtag|
    #   text_without_urls.gsub!(hashtag.strip, "")
    # end
    # truncate words longer than 
    words ="#{text_without_urls}".split(" ")
    
    for w in words
      if w.length >= 25
        if w.strip.match(/^\?|^\/|^\./) # This is a broken query string
          text_without_urls.gsub!(w, "")
        else
          text_without_urls.gsub!(w, "#{w[0..25]}...")
        end
      end
    end
   
    "#{text_without_urls}".gsub("  ", " ").
      gsub("!!", "!").
      gsub("  ", " ").
      gsub("! !", "!").
      gsub("  ", " ").
      gsub(" ,", ",").
      gsub(" .", ".").
      gsub("  ", " ").
    strip # Remove stupid characters and whitespace
  end
  
  def basic_clean(txt)
    words = "#{txt}".split(" ")
    
    for w in words
      if w.length >= 25
        if w.strip.match(/^\?|^\/|^\./) # This is a broken query string
          txt.gsub!(w, "")
        else
          txt.gsub!(w, "#{w[0..25]}...")
        end
      end
    end
   
    "#{txt}".gsub("  ", " ").
      gsub("!!", "!").
      gsub("  ", " ").
      gsub("! !", "!").
      gsub("  ", " ").
      gsub(" ,", ",").
      gsub(" .", ".").
      gsub("  ", " ").
    strip # Remove stupid characters and whitespace
  end    
end 