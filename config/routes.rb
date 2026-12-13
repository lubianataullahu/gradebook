Rails.application.routes.draw do
  root "welcome#index"
  get "welcome", to: "welcome#index"
  get "stats/courses/:id", to: "welcome#statistics", as: :course_statistics, defaults: { format: :json }

  get    "login",  to: "sessions#new"
  post   "login",  to: "sessions#create"
  delete "logout", to: "sessions#destroy"

  namespace :instructor do
    root "home#show"
    resource :profile, only: %i[edit update]
    resources :students
    resources :courses do
      resources :assessment_items, except: %i[index show]
      resources :enrollments, only: %i[index new create destroy] do
        resources :grades, except: :show
      end
    end
  end

  namespace :student do
    root "home#show"
    resources :enrollments, only: :show
  end

  namespace :api, defaults: { format: :json } do
    resources :students, except: %i[new edit]
    get "students/:student_id/transcript", to: "transcripts#show", as: :student_transcript
    post "grades", to: "grades#create"
  end

  get "up" => "rails/health#show", as: :rails_health_check
end
