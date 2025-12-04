Rails.application.routes.draw do
  get "home/index"
  get '/health', to: ->(_) { [200, {}, ['OK']] }

  devise_for :users

  # Web HTML routes (leave as-is)
  scope module: "api/v1" do
    get "/jobs/new", to: "jobs#new", as: "new_job"
    post "/jobs", to: "jobs#create"
    get "/jobs/:id/edit", to: "jobs#edit", as: "edit_job"
    patch "/jobs/:id", to: "jobs#update"
    get "/jobs/:id", to: "jobs#show", as: "job"
    get "/jobs", to: "jobs#index"
    get "/jobs/:job_id/apply", to: "applications#new", as: "new_job_application"
    post "/jobs/:job_id/apply", to: "applications#create"
    delete "/jobs/:id", to: "jobs#destroy"
  end

  # API routes
  namespace :api do
    namespace :v1 do

      # FIXED LOGIN ROUTE
      post "login", to: "auth#login"

      resources :jobs do
        resources :applications, only: [:index, :create]
      end

      resources :applications
    end
  end

  root to: 'home#index'
end
