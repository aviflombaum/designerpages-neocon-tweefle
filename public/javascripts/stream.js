var Tweets = [];

var startNextTweetBufferTimeout = false;
var startingNextTweet = false;
var startNextTweetCalls = 0;
var startNextTweetInterval = null;
var loadingTweet = false;
var loadTweetBufferTimeout = false;
var loadTweetCalls = 0;

// The bestest event-delegator ever!
jQuery.fn.delegate = function(eType, r) {
  return this.bind(eType, function(e) {
		var $t = $(e.target); 
		for(var s in r) {
			if($t.is(s)) {
				return r[s].apply(this, arguments)
			}		
		}
	})
};

EditTweet = function(tweet_id){
	$tweet = $("#"+tweet_id);
	tweetInQueue = FindTweetInQueue($tweet);
	if (tweetInQueue){
		tweet = tweetInQueue[0];
		$("#edit_tweet").html("<p class='"+tweet_id+"'>"+(tweet.from_twitter_user_name+": "+ tweet.processed_tweet_text).substring(0, 72)+"...</p>");
		paths_options_html = ""
		selected_path = RandomPath()
		$.each(Paths, function(i,path){
			if (parseInt(i) == parseInt(selected_path)){
				selected_html = " selected='selected'"
			} else {
				selected_html = "";
			}
			paths_options_html += "<option value='"+i+"'"+ selected_html +">"+path.name+"</option>";
	 	});
		paths_select_html = "<select>"+paths_options_html+"</select>";
		$("#edit_tweet").append("<ul><li><a href='#'>Start</a> "+ paths_select_html +" </li><li><a href='#'>Promote</a></li><li><a href='#'>Delete</a></li></ul>");
	};
};

ReloadHTMLQueue = function(){
	$("#queue").html("<ul></ul>");
	$.each(Tweets, function(i, tweet){
		$("#queue ul").append("<li class='tweet_"+tweet.id+"'><a href='#'>"+(tweet.from_twitter_user_name+": "+ tweet.processed_tweet_text).substring(0, 72)+"...</a></li>");
	});
};

ControlShortcuts = function(){
	var isCtrl = false; 
	$(document).keyup(function (e) { 
		if(e.which == 17) isCtrl=false; 
	}).keydown(function (e) { 
		if(e.which == 17) isCtrl=true; 
		if(e.which == 83 && isCtrl == true) { // Start - S
			return false; 			
		};
		if(e.which == 78 && isCtrl == true) { // Next Tweet - N
			StartNextTweet();
			return false; 
		};
		if(e.which == 77 && isCtrl == true) { // Menu - M
			if ($("#controls").is(":hidden")) {
				$("#controls").show();
			} else {
				$("#controls").hide();
			}; 
			return false; 
		};
		if(e.which == 72 && isCtrl == true) { // Hide - H
			$("#controls, #edit_tweet, #queue, #done, #off, #on").toggle();
			return false; 
		};
		
	});
};

ControlBinds = function(){
	$("#load_tweets").click(function(){
		clearTimeout(loadTweetBufferTimeout);
		loadingTweet = false;
		LoadTweets();
		return false;
	});
	$("#start_next_tweet").click(function(){
		StartNextTweet();
		return false;
	});
	$("#view_queue").click(function(){
		ReloadHTMLQueue();
		return false;
	});
	$("#queue").delegate("click", {
		"a": function(e) { 
			EditTweet($(e.target).parents("li").attr("class"));
			return false;
		}
	});
	$("#edit_tweet").delegate("click", {
		"a": function(e) { 
			action = $(e.target).html();
			tweet_id = $("#edit_tweet p").attr("class")
			$tweet = $("#"+tweet_id);
			tweetInQueue = FindTweetInQueue($tweet);
			if (tweetInQueue){
				switch(action){
					case "Start":
						Tweets.splice(tweetInQueue[1],1); 
						$tweet.Animate(Paths[$("#edit_tweet select option:selected").attr("value")]);
						break;
					case "Promote":
						Tweets.splice(tweetInQueue[1],1); 
						Tweets.unshift(tweetInQueue[0]);
						break;
					case "Delete":
						Tweets.splice(tweetInQueue[1],1); 
						break;
				};				
			}
			ReloadHTMLQueue();
			return false;
		}
	});
};

RandomPath = function(){
	console.log("RandomPath");
	return Math.floor(Math.random()*(Paths.length))
};

PickTweet = function(){
	console.log("PickTweet");	
	tweet = Tweets.shift();
	if (tweet){	return $("#tweet_"+tweet.id);}
};

PickPath = function(){
	// return Paths[2];
	console.log("PickPath");		
	return Paths[RandomPath()];
};

FindTweetInQueue = function($t){
	console.log("FindTweetInQueue");
	tweetInQueue = jQuery.map(Tweets, function(t, i){
	  if (parseInt($t.data("id")) == parseInt(t.id)) return [t,i];
	});
	return (tweetInQueue.length > 0) ? tweetInQueue : null;
};

LoadTweets = function(){
	console.log("LoadTweets");
	loadTweetCalls += 1;
	console.log("load tweet called", loadTweetCalls)
	if (!loadingTweet){
		loadingTweet = true;
		$.getJSON('/stream/feed', InitiateTweets);
	};

};

InitiateTweets = function(data){
	console.log("InitiateTweets");
	$.each(data, function(i,item){
		// Check if this exists or was already in queue
		if (!($("#tweet_"+item.tweet.id)[0])){
			Tweets.push(item.tweet);
			BuildTweet(item.tweet);			
		};
		// console.log(item.tweet)
 	});
	loadTweetBufferTimeout = setTimeout(function(){
		loadingTweet = false;
	},5000);
};


BuildTweet = function(tweet){
	console.log("BuildTweet");
	tweet_class = tweet.treatment ? tweet.treatment.name : "";
	avatar_class = tweet.avatar || 'boy-avatar';
	tweet_html = "<div class=\"tweet "+tweet_class+" off\" id=\"tweet_"+tweet.id+"\"><div class=\"corners\"><div class=\"wrapper\"><div class=\"t\"></div><div class=\"content\">";
	if (tweet.images[0]){
		tweet_html += "<img src='"+tweet.images[0].public_default_cropped_url+"' alt='' />";
	};
	tweet_html += "<p>"+tweet.processed_tweet_text+"</p>";
	tweet_html += "<small>"+tweet.from_twitter_user_name+"</small></div></div></div><div class=\"b\"><div></div></div><div class=\""+avatar_class+"-avatar\"></div></div>";
	$tweet = $(tweet_html);
	
	$tweet.data("id", tweet.id);
	
	$("body").append($tweet);	
};

OnTweets = function(){
	console.log("OnTweets");
	return $(".tweet.on");
}
OnTweetsCount = function(){
	console.log("OnTweetsCount");
	$on_tweets = OnTweets();
	return ($on_tweets[0]) ? $on_tweets.length : 0
}

StartNextTweet = function(){
	console.log("StartNextTweet");
	startNextTweetCalls += 1;
	console.log("start next tweet called", startNextTweetCalls)	
	if (OnTweetsCount() < 5){ // Should It Send a Tweet?
		if (Tweets.length < 10){	// Should We Fire LoadTweets
			// LoadTweets();
		};
		// Pick A Tweet
		if (!startingNextTweet){
			startingNextTweet = true;
			$tweet = PickTweet();
			if ($tweet && $tweet[0]){
				// Pick a Path
				path = PickPath();
				// Animate Tweet
				$tweet.Animate(path);			
			};
		}
		startNextTweetBufferTimeout = setTimeout(function(){
			startingNextTweet = false;
		}, 200)
	};
	// How / When to Clean Out Old HTML
};

$.fn.Animate = function(path){
	console.log("Animate");	
	$obj = $(this);
	if ($obj.attr("id").match("tweet")){ 
		if ($obj.attr("class").match("on") || $obj.data("path")){
			return false;
		}
		RemoveTweetFromQueue($obj); 
	};
	animation = new AnimatorChain(AssignPath($obj, path), {resetOnPlay: false});
	// console.log(animation)
	$obj.data("animation", animation)
	// console.log($obj.attr("id") + " has started animating on "+ path.name);
	animation.toggle();
	$obj.removeClass("off");
	$obj.addClass("on");	
	return false;	
};

AssignPath = function($obj, path){
	console.log("AssignPath");	
	var animators = [];
	// var $obj = $(this);
	var default_duration = 10000;
	var default_transition = Animator.tx.linear;
	var klass = $obj.attr("class");
	$obj.addClass(path.start_class);		
	$.each(path.steps, function(i, step) {
		from_star = step.from || path.steps[i-1].to;
		to_star = step.to;
		step_duration = step.duration || default_duration;
		transition = step.transition || default_transition;
		animators[i] = new Animator({
			duration: step_duration, transition: default_transition, 
			interval: 0, resetOnPlay: false, 
			onComplete: function(){
				// FinishedAnimation();
				console.log("FinishedAnimation")
				console.log($obj.data("id"), $obj.data("path"), path, step, i)
				// // console.log($obj.data("animators"), $obj.data("path"), $obj.data("animation"))
				// // console.log($obj.attr("id")+ " is on step "+ i +" of "+ (path.steps.length-1)+ " on "+path.name);
				// // console.log("...went to "+path.steps[i].to);	
				if ($obj.attr("id").match("tweet")){ // Tweet
					if (($obj.data("path").steps.length-1) == i) { // Animation Chain is Done
						ShutOffTweet($obj);
						console.log($obj.attr("id") + " is done animating on "+ path.name);
				// 		// StartNextTweet();
					};		
				};	
				
			}
		}).addSubject(new CSSStyleSubject($obj, (klass+" "+from_star), (klass+" "+ to_star)));
	});
	$obj.data("animators", animators);
	$obj.data("path", path);	
	return animators;
};

FinishedAnimation = function($obj, path, step, i){
};

RemoveTweetFromQueue = function($tweet){
	console.log("RemoveTweetFromQueue")
	tweetInQueue = FindTweetInQueue($tweet);
	if (tweetInQueue){
		if (parseInt(Tweets[tweetInQueue[1]].id) == parseInt($tweet.data("id"))){
			Tweets.splice(tweetInQueue[1],1); 
			console.log("Removed from queue ", $tweet.data("id"), $tweet)	
		} else {
			// RemoveTweetFromQueue($tweet);
		};
	};					
};

ShutOffTweet = function($tweet){
	console.log("ShutOffTweet")
	console.log("Shutting off ", $tweet.data("id"), $tweet)
	$tweet.removeClass("on");
	$tweet.addClass("done");
	$tweet.removeClass($tweet.data("path").start_class);
	RemoveTweetFromQueue($tweet);
	StartNextTweet();
	// console.log("Shut off ", $tweet.data("id"), $tweet)	
};

$(function() {
	ControlShortcuts();
	ControlBinds();

	// startNextTweetInterval = setInterval(function(){
	// 	if (OnTweetsCount() < 5){
	// 		StartNextTweet();				
	// 	};
	// }, 5000);			
	// StartNextTweet();
	// setTimeout(function(){
	// 	LoadTweets();
	// },1000);
});