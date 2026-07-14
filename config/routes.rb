Rails.application.routes.draw do
  devise_for :users, path: "users"

  devise_scope :user do
    authenticated :user do
      root "dashboard#index", as: :authenticated_root
    end

    unauthenticated :user do
      root "devise/sessions#new", as: :unauthenticated_root
    end
  end

  resources :customers do
    collection do
      get :import
      post :import
      get :export
    end
  end
  resources :reminders do
    member do
      patch :toggle_done
    end
  end
  resource :settings, only: [:show, :update], controller: :settings do
    patch :regenerate_api_token
  end
  resources :message_templates
  resources :memberships, only: [:update, :destroy]
  resources :invitations, only: [:show, :create, :destroy], param: :token do
    post :accept, on: :member
  end

  namespace :api do
    namespace :v1 do
      resources :customers
      resources :reminders
      resources :message_templates
      get :profile, to: "profile#show"
    end
  end
end
