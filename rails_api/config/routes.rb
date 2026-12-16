Rails.application.routes.draw do
  resources :recurring_transactions, only: [:create, :update, :index, :destroy]
  resources :scheduled_transactions, only: [:index]

  if Rails.env.production?
    get "/", to: "frontend#index"
    get "/scheduled-transactions", to: "frontend#index"
  else
    post :setup, to: 'test#setup'
    post :teardown, to: 'test#teardown'
  end
end
