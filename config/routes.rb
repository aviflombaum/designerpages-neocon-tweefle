ActionController::Routing::Routes.draw do |map|
  map.resources :settings

  map.resources :settings
  map.resources :users

  map.resource :session
  map.logout '/logout', :controller => 'sessions', :action => 'destroy'
  map.login '/login', :controller => 'sessions', :action => 'new'
  map.register '/register', :controller => 'users', :action => 'create'
  map.signup '/signup', :controller => 'users', :action => 'new'

  map.resources :people
  map.resources :tweets, :collection => {:moderate => :get, :search => :get}, :has_many => [:images]
  map.moderate_canned_tweets '/tweets/moderate/canned', :controller => 'tweets', :action => 'moderate_canned'
  map.moderate_person_tweets '/people/:id/tweets/moderate', :controller => 'people', :action => 'moderate_tweets'
  map.tumblr '/tweets/tumblr/:id', :controller => 'tweets', :action => 'tumblr'
  
  map.stream_feed_path '/stream/feed.:format', :controller => 'stream', :action => 'feed'
  map.vertical_path '/stream/vertical', :controller => 'stream', :action => 'vertical'
  map.stream_demo '/stream/show', :controller => 'stream', :action => 'show'
  map.stream_path '/stream/:screen_id', :controller => 'stream', :action => 'index'
  
  map.sandbox_stream '/sandbox/stream/:screen_id', :controller => 'sandbox', :action => 'stream', :defaults => {:screen_id => 'web'}
  map.sandbox_widget '/sandbox/widget', :controller => 'sandbox', :action => 'widget'
  map.sandbox '/sandbox/:action', :controller => 'sandbox'

  map.neocon_11 '/neocon-11', :controller => 'sandbox', :action => 'neocon_11'
  map.neocon_11_full '/neocon-11-full', :controller => 'sandbox', :action => 'neocon_11_full'
  
  map.live '/live/:action', :controller => 'live'
  # The priority is based upon order of creation: first created -> highest priority.

  # Sample of regular route:
  #   map.connect 'products/:id', :controller => 'catalog', :action => 'view'
  # Keep in mind you can assign values other than :controller and :action

  # Sample of named route:
  #   map.purchase 'products/:id/purchase', :controller => 'catalog', :action => 'purchase'
  # This route can be invoked with purchase_url(:id => product.id)

  # Sample resource route (maps HTTP verbs to controller actions automatically):
  #   map.resources :products

  # Sample resource route with options:
  #   map.resources :products, :member => { :short => :get, :toggle => :post }, :collection => { :sold => :get }

  # Sample resource route with sub-resources:
  #   map.resources :products, :has_many => [ :comments, :sales ], :has_one => :seller
  
  # Sample resource route with more complex sub-resources
  #   map.resources :products do |products|
  #     products.resources :comments
  #     products.resources :sales, :collection => { :recent => :get }
  #   end

  # Sample resource route within a namespace:
  #   map.namespace :admin do |admin|
  #     # Directs /admin/products/* to Admin::ProductsController (app/controllers/admin/products_controller.rb)
  #     admin.resources :products
  #   end

  # You can have the root of your site routed with map.root -- just remember to delete public/index.html.
  map.root :controller => "site"

  # See how all your routes lay out with "rake routes"

  # Install the default routes as the lowest priority.
  # Note: These default routes make all actions in every controller accessible via GET requests. You should
  # consider removing the them or commenting them out if you're using named routes and resources.
  map.connect ':controller/:action/:id'
  map.connect ':controller/:action/:id.:format'
end
