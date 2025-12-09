Rails.application.routes.draw do
  get "home/index"
  
  devise_for :users, path: '', path_names: {
    sign_in: 'sign_in',
    sign_out: 'sign_out',
    sign_up: 'sign_up',
    password: 'password',
    confirmation: 'confirmation',
    unlock: 'unlock'
  }, controllers: {
    registrations: 'users/registrations',
    sessions: 'users/sessions'
  }

  # Preferences routes
  resource :preferences, only: [:edit, :update]
  
  # Profile route
  get 'profile', to: 'profiles#show', as: 'profile'
  
  # Swipe routes
  get 'swipe', to: 'articles#swipe', as: 'swipe_articles'
  get 'liked', to: 'articles#liked', as: 'liked_articles'
  get 'articles/:id/read', to: 'articles#read', as: 'read_article'
  resources :swipes, only: [:create]

  root "home#index"

  get "up" => "rails/health#show", as: :rails_health_check
end
