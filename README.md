# Tweefle for NeoCon 09

![Preview](preview.png)

[Watch Video](http://archive.avi.nyc/videos/24/stream)

## Overview

For NeoCon '09 we want to create an application that aggregates and syndicates all the real-time conversations about NeoCon from Twitter.
Additionally, in order to encourage participation, we'll be having raffles. Every tweet is a raffle ticket.

Description

1. The Main Application

Homepage
Stream
People
Leaderboard

Rules
About

Moderate
Raffle
Settings

2. The Tweefle Bots

DeTweeter (Twitter Downloader)

Downloads Tweets from Search Parameters  
Parses them for Image URLS
Creates Local Tweets

Should run every 10 minutes.

ReTweeter (Twitter )

Takes approved tweets (or tweets marked for retweeting) and retweets them to @neocon09 / @neoconchicago

Runs every 1 minute.

3. Models

Tweet - Stores local copy of tweets downloaded by the DeTweeter

twitter_id - Corresponds to the twitter id.

to_twitter_user_id - The ID of the user on twitter that this tweet was sent to.
from_twitter_user_id - The ID of the user on twitter that sent this tweet.

to_twitter_user_name - The name of the user on twitter that this tweet was sent to.
from_twitter_user_name - The name of the user on twitter that sent this tweet.

from_twitter_user_profile_image_url - Avatar URL for the person who sent the tweet. Should validate image extension if not, assign one of the defaults.

raw_tweet_text - The raw text of the tweet.
processed_tweet_text - The filtered and formatted version of the tweet.

tweeted_at - The time the tweet was sent.

tweet_avatar - The avatar version to use.

status - New, Approved, Deleted, Spam, defaults to New

treatment_id - The id of the treatment to use, defaults to the blue balloon.

sponsor_id - The sponsor of the tweet. Somewhat corresponds to the treatment, defaults to null.

urls - A raw text field with comma-separated URLS parsed from the tweet
destination_urls - A raw text field, also comma-separated, of the actual urls (should follow and find tinyurl, ping.fm, all the url shortners)

inline_image_urls - A raw text field, also comma-separated, of all the urls that are of images (filters from flickr, tweetpic)

moderator_id - FK to the User that moderated this tweet, defaults to null.

from_person_id - FK to the Person that sent this tweet, a local copy of their account.
to_person_id - FK to the Person that this tweet was sent too, referencing the local copy of their account in the peoples table.

User - Users of the tweefle application (restful auth generator)

role - admin, editor, guest

Person - People on twitter

twitter_id
twitter_user_name
twitter_profile_image_url
sent_tweet_counts
received_tweet_counts
status - Banned, Trusted, Unverified (default)

Sponsor - Corresponds to special tweets

name
treatment_id

Raffle

name
start_time
end_time
tweet_count
people_count
prize

Ticket 

raffle_id
tweet_id
person_id

Setting

name
value

Treatments

name




