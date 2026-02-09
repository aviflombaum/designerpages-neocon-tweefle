task :tweefle_stats => :environment do
  puts "Total Tweets: #{Tweet.count}"
  puts "Total People: #{Person.count}"
  puts "Total Images: #{TweetImage.parents.all(:conditions => ['tweet_id IS NOT NULL']).count}"
  puts "Total Followers Count: #{Person.followers_count}, Avg: #{Person.avg_followers_count}"
  puts "Total Unique Links: #{Tweet.unique_links_count} (HTML: #{(Tweet.unique_destination_urls.size-1)}, Images: #{(Tweet.unique_inline_image_urls.size-1)})"
  puts "Total First Time Tweeple: #{Person.first_time_tweeple.count}"
  # How many tweets were from first time tweeple? - Done
  puts "Total Conversations: #{Tweet.conversations.count}"
  # Total Tweet Conversation Count (how many tweets were @replies?) / List - Done
  puts "Total RTs: #{Tweet.retweets.count}"
  # How many RTs / List? - Done
  # How many tweets were sent from @designerpages booth, regarding tweeting from booth, or signing up for twitter with @designerpages? - Done
  puts "Total About DP: #{Tweet.about_dp.count}"
  # 
  # 
end

task :generate_keywords_and_frequency => :environment do
  common_word_regex = /(#{COMMON_WORDS.collect{|w| "\s#{w}\s"}.join("|")})/i
  
  @keywords = {}
  @processed = 0
  
  Tweet.paginated_each do |tweet|
    @processed += 1
    raw_text = tweet.raw_tweet_text
    
    unless raw_text.blank?
      raw_text_without_periods = raw_text.gsub(".", "")
    
      raw_text_without_commas = raw_text_without_periods.gsub(",", " ")
    
      raw_text_without_question_marks = raw_text_without_commas.gsub("?", " ")
    
      raw_text_without_exclamation_marks = raw_text_without_question_marks.gsub("!", " ")

      raw_text_without_parenthesis = raw_text_without_exclamation_marks.gsub("(", " ").gsub(")", " ")
      
      raw_text_without_quotes = raw_text_without_parenthesis.gsub("\"", " ").gsub("'", " ")
    
      raw_text_without_punctuation = raw_text_without_quotes
    
      raw_text_without_common_words = " #{raw_text_without_punctuation} ".gsub(common_word_regex, " ") if raw_text_without_punctuation
    
      raw_text_without_common_words.split(" ").each do |word|
        word = word.to_s.downcase.strip
        
        if @keywords[word.to_s.to_sym]
          @keywords[word.to_s.to_sym][:count] += 1
          @keywords[word.to_s.to_sym][:tweet_ids] << tweet.id
          puts "Possible trend: #{word.to_s} with 50..." if @keywords[word.to_s.to_sym][:count] == 50
          puts "Possible trend: #{word.to_s} with 100..." if @keywords[word.to_s.to_sym][:count] == 100
          puts "Possible trend: #{word.to_s} with 150..." if @keywords[word.to_s.to_sym][:count] == 150                    
          puts "Possible trend: #{word.to_s} with 200..." if @keywords[word.to_s.to_sym][:count] == 200                              
        else
          @keywords[word.to_s.to_sym] = {:count => 1, :tweet_ids => [tweet.id]}
        end unless word.empty? || " #{word} ".match(common_word_regex)
      
      end unless raw_text_without_common_words.empty?
    end
    # break if @processed >= 500
  end
  
  File.open("#{RAILS_ROOT}/lib/tasks/keyword_data.full.csv", 'w') do |f|
    @keywords.each do |k,v|
      f.puts "\"#{k.to_s}\",\"#{v[:count]}\",\"#{v[:tweet_ids].join(",")}\"\n"
    end
  end
  
end