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
    resources :spaces
    resources :users

    root to: "posts#index"
  end

  resources :spaces, only: [ :index ]
  resource :session, only: [ :new, :create, :destroy ]

  get "/join/:join_code", to: "memberships#new"
  post "/join/:join_code", to: "memberships#create"

  scope "/:space_slug" do
    resources :posts, only: %i[ index show ]

    root to: "posts#index"
  end
end
