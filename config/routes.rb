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
  
  # Profile routes
  get 'profile', to: 'profiles#show', as: 'profile'
  get 'users/:id/profile', to: 'profiles#show', as: 'user_profile'
  
  # Swipe routes
  get 'swipe', to: 'articles#swipe', as: 'swipe_articles'
  get 'liked', to: 'articles#liked', as: 'liked_articles'
  get 'public', to: 'articles#public', as: 'public_articles'
  get 'articles/:id/read', to: 'articles#read', as: 'read_article'
  resources :swipes, only: [:create]
  
  # Comments routes
  resources :news_articles, only: [] do
    resources :comments, only: [:create, :destroy] do
      resources :comment_reactions, only: [:create], path: 'reactions'
    end
  end

  root "home#index"

  get "up" => "rails/health#show", as: :rails_health_check
end
