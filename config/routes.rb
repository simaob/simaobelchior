Rails.application.routes.draw do
  constraints(host: /(\A|\.)simaobelchior\.net\z/) do
    get "(*path)", to: redirect { |_params, request| "https://simaobelchior.com#{request.fullpath}" }
  end

  # Authentication routes
  get "login" => "sessions#new", as: :login
  post "login" => "sessions#create"
  delete "logout" => "sessions#destroy", as: :logout

  # Blog routes
  get "blog" => "articles#index", as: :blog
  get "blog/feed" => "articles#feed", as: :blog_feed, defaults: { format: :rss }
  get "blog/:slug" => "articles#show", as: :article

  # Other people's sites, also as OPML for feed readers
  get "blogroll(.:format)" => "links#index", as: :blogroll, constraints: { format: /html|opml/ }

  # Admin namespace (to be used for blog management)
  namespace :admin do
    root to: "dashboard#index"
    get "visits" => "visits#index", as: :visits
    # Game visits had a page of their own before they joined the Visits page
    get "visits/games", to: redirect("/admin/visits?site=games")
    get "games" => "games#index", as: :games
    resources :articles do
      post :toggle_publish, on: :member
    end
    resources :links, except: :show
    resources :secret_santas, path: "secret-santas" do
      post :draw, on: :member
      scope module: :secret_santas do
        resources :participants, only: %i[create update destroy]
        resources :exclusions, only: %i[create destroy]
      end
    end
  end

  # Each person's Secret Santa page, behind the token in their link
  get "secret-santa/:token" => "secret_santas#show", as: :secret_santa, format: false

  # Opening the presents together, behind the Secret Santa's own token
  scope "secret-santa/reveal/:token", controller: :secret_santa_reveals, format: false do
    get "/", action: :show, as: :secret_santa_reveal
    get "done", action: :done, as: :secret_santa_reveal_done
    get ":way", action: :way, as: :secret_santa_reveal_way, constraints: { way: /clues|guess|countdown/ }
    get ":way/:step", action: :turn, as: :secret_santa_reveal_turn, constraints: { way: /clues|guess/, step: /\d+/ }
  end

  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  get "about" => "home#about"
  get "games" => "home#games"
  get "2026" => "home#year_in_review", as: :year_in_review
  # The games' static pages call this to count a visit, see GameVisitsController
  post "games/opened" => "game_visits#create", as: :game_visits
  post "games/events" => "game_events#create", as: :game_events

  # Defines the root path route ("/")
  root "home#index"
end
