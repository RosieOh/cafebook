Rails.application.routes.draw do
  root "dashboards#show"

  resource :session, only: %i[ new create destroy ]
  resources :passwords, param: :token, only: %i[ new create edit update ]

  resources :memos
  resources :orders, only: %i[ index show ] do
    resources :memos, only: :create, module: :orders
  end
  resources :daily_stats, only: %i[ index create ]
  resources :settings, only: %i[ index edit update ]
  resources :shops, only: %i[ new create ]
  resource :kiosk_status, only: :show

  namespace :api do
    namespace :v1 do
      resources :orders, only: %i[ index show ]
    end
  end

  get "hello", to: "hello#show"

  # 앱이 떠 있는지 확인하는 주소. 상태 점검용
  get "up" => "rails/health#show", as: :rails_health_check
end
