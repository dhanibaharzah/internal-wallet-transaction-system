Rails.application.routes.draw do
  # Health check
  get "up" => "rails/health#show", as: :rails_health_check

  # API routes
  namespace :api do
    # Authentication routes
    post 'auth/sign_in', to: 'auth#sign_in'
    delete 'auth/sign_out', to: 'auth#sign_out'
    get 'auth/profile', to: 'auth#profile'

    # User management
    resources :users, only: [:index, :show, :create, :update]

    # Team management
    resources :teams, only: [:index, :show, :create, :update]

    # Stock management
    resources :stocks, only: [:index, :show, :create, :update] do
      member do
        get :price
      end
    end

    # Wallet management
    resources :wallets, only: [:index, :show] do
      member do
        put :refresh_balance
      end
    end

    # Transaction management
    resources :transactions, only: [:index, :show] do
      collection do
        post :credit
        post :debit
        post :transfer
      end
    end
  end

  # Root route
  root to: proc { [200, {}, ['Internal Wallet Transaction System API']] }
end
