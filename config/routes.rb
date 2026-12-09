Rails.application.routes.draw do
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Debug information
  mount MissionControl::Jobs::Engine, at: "/debug/jobs"

  namespace :admin do
    resources :posts
    resources :users, only: %i[ index destroy ]
    resource :invite_link, only: :create
    resource :account, only: %i[ edit update ]

    root to: "posts#index"
  end

  resources :posts, only: %i[ index show ] do
    resource :reaction, only: %i[ create destroy ]
    resources :comments, only: %i[ create destroy ]
  end
  resource :session, only: [ :new, :create, :destroy ]

  get "/join/:join_code", to: "join#new", as: :join
  post "/join/:join_code", to: "join#create"

  get "/setup", to: "setup#new", as: :setup
  post "/setup", to: "setup#create"

  root to: "posts#index"
end
