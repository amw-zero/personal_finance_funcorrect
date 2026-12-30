Rails.application.routes.draw do
  resources :recurring_transactions, only: [:create, :update, :index, :destroy]
  resources :scheduled_transactions, only: [:index]

  if Rails.env.test?
    post :setup, to: 'test#setup'
    post :teardown, to: 'test#teardown'
  end

  if Rails.env.production?
    get '/up', to: ->(_env) { [200, { 'Content-Type' => 'text/plain' }, ['ok']] }
    root 'frontend#index'
    get '/index', to: 'frontend#index', constraints: { format: 'html' }
    get '/scheduled-transactions', to: 'frontend#index'
  end
end
