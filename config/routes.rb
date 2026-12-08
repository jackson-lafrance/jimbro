Rails.application.routes.draw do
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker
  #
  get "/signup", to: "members#new"
  post "/members", to: "members#create"

  get "/login", to: "authentication#new"
  post "/login", to: "authentication#create"
  delete "/logout", to: "authentication#destroy"

  get "/trainer", to: "trainer#show"
  post "/trainer", to: "trainer#create"
  delete "/trainer/availability/:id", to: "trainer#destroy", as: :cancel_availability

  get "/admin", to: "admin#show"
  post "/admin", to: "admin#create"
  delete "/admin/classes/:id", to: "admin#destroy", as: :cancel_group_class

  get "/dashboard", to: "dashboard#show"
  post "/dashboard", to: "dashboard#create"
  delete "/dashboard/sessions/:session_id", to: "dashboard#destroy", as: :cancel_registration
  post "/dashboard/personal-training", to: "dashboard#book", as: :book_personal_training

  # Defines the root path route ("/")
  root "authentication#new"
end
