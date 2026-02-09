# Tweefle for NeoCon 09

![Preview](preview.png)

[Watch Video](http://archive.avi.nyc/videos/24/stream) | [See It Live](https://archive.avi.nyc/archive/tweefle)

A fullscreen Twitter wall built by [Avi Flombaum](https://avi.nyc) at [Designer Pages](https://www.designerpages.com) for the NeoCon trade shows in Chicago (2009–2011).

## Overview

For NeoCon '09 we created an application that aggregates and syndicates all the real-time conversations about NeoCon from Twitter. Tweets tagged with the event hashtag (#NeoCon09, #NeoCon10, #NeoCon11) streamed across large-format screens on the show floor — profile photos, tweet text, and timestamps flowing in real time with animated transitions.

To encourage participation, every hour a tweet was picked from the stream at random and the author won a prize from one of the exhibiting brands. Every tweet was a raffle ticket — it turned the wall into a game, with attendees tweeting the hashtag hoping to see their name pop up on the big screen.

## The Tweefle Bots

**DeTweeter** (Twitter Downloader)
- Downloaded tweets from search parameters every 10 minutes
- Parsed them for image URLs (twitpic, flickr)
- Created local tweet records

**ReTweeter** (Twitter Republisher)
- Took approved tweets and retweeted them to @neocon09 / @neoconchicago
- Ran every 1 minute

## Stack

- **Rails 2.3.11** with MySQL
- **MongoMapper** for trends and heartbeat data
- **HTTParty + Patron** for Twitter API integration
- **Nokogiri** for HTML/image parsing
- **ImageScience** for avatar processing
- **AWS S3** for image storage
- **Flash (SWF)** for the original fullscreen display client

## Models

**Tweet** — Local copy of every downloaded tweet with moderation status
- `twitter_id` — Corresponds to the twitter id
- `to_twitter_user_id` / `from_twitter_user_id` — User IDs on Twitter
- `to_twitter_user_name` / `from_twitter_user_name` — User names on Twitter
- `from_twitter_user_profile_image_url` — Avatar URL for the sender
- `raw_tweet_text` — The raw text of the tweet
- `processed_tweet_text` — The filtered and formatted version
- `tweeted_at` — The time the tweet was sent
- `tweet_avatar` — The avatar version to use
- `status` — New, Approved, Deleted, Spam (defaults to New)
- `treatment_id` — The visual treatment to use (defaults to blue balloon)
- `sponsor_id` — The sponsor of the tweet
- `urls` — Comma-separated URLs parsed from the tweet
- `destination_urls` — Resolved URLs (follows tinyurl, ping.fm, etc.)
- `inline_image_urls` — Image URLs filtered from flickr, tweetpic
- `moderator_id` — FK to the User that moderated this tweet
- `from_person_id` / `to_person_id` — FK to local Person records

**Person** — Local copy of Twitter users
- `twitter_id`, `twitter_user_name`, `twitter_profile_image_url`
- `sent_tweet_counts`, `received_tweet_counts`
- `status` — Banned, Trusted, Unverified (default)

**Sponsor** — Exhibitor brands linked to sponsored tweets
- `name`, `treatment_id`

**Raffle** — Hourly prize drawings from the tweet stream
- `name`, `start_time`, `end_time`, `tweet_count`, `people_count`, `prize`

**Ticket** — Raffle entries (one per tweet)
- `raffle_id`, `tweet_id`, `person_id`

**Treatment** — Visual themes for tweet display (colored speech bubbles)

**Setting** — Runtime configuration (hashtag, refresh rate, etc.)

**User** — Application users (admin, editor, guest)

## The Main Application

- **Homepage** — Dashboard
- **Stream** — Live tweet stream
- **People** — Twitter user directory
- **Leaderboard** — Top tweeters
- **Moderate** — Tweet moderation queue
- **Raffle** — Prize drawing interface
- **Settings** — Runtime configuration

## Data

The original production database from NeoCon 2009 contained ~4,000 approved tweets from 733 unique Twitter users. This data survives in SQL dumps and CSV exports.

## The Revival (2026)

The tweet data was extracted and rebuilt as a modern recreation within [Avichive](https://archive.avi.nyc), a Rails 8 archive browser app. The revival streams the original 2009 tweets with real profile photos (via [unavatar.io](https://unavatar.io)), attached twitpic images, and links back to the original posts on X.com — many of which are still live 17 years later.

## Events

- **NeoCon 2009** — Chicago, June 2009 (first year)
- **NeoCon 2010** — Chicago, June 2010
- **NeoCon 2011** — Chicago, June 2011 (final year)
