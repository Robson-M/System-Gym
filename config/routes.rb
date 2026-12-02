Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check

  root "students#index"

  devise_for :users, controllers: {
    registrations: "users/registrations"
  }

  resources :users, only: [ :index, :destroy ]
  resources :settings, only: [ :index ]
  resources :turnstiles, only: [ :index ]
  resources :statistics, only: [ :index ]
  resources :plans, except: [ :show ]
  resources :gyms, only: [ :update ]

  resources :students do
    resources :payments, only: [ :index, :create, :destroy ]
  end
end
