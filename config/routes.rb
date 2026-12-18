Rails.application.routes.draw do
  root "purchase_requests#index"

  resources :purchase_requests, only: %i[index new create show] do
    resource :decision, only: :create
  end

  # Demo only: switches the current user without a password.
  resource :demo_session, only: :create

  namespace :api, defaults: { format: :json } do
    resources :purchase_requests, only: :index
  end

  get "up" => "rails/health#show", as: :rails_health_check
end
