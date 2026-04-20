Rails.application.routes.draw do
  resources :posts
  resources :clients

  get "up" => "rails/health#show", as: :rails_health_check

  root "clients#index"
end
