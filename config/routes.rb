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
    registrations: 'users/registrations'
  }

  # Preferences routes
  resource :preferences, only: [:edit, :update]

  root "home#index"

  get "up" => "rails/health#show", as: :rails_health_check
end
