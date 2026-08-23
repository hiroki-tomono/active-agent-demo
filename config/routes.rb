Rails.application.routes.draw do
  root "demos#index"

  post "/plain",     to: "demos#plain"
  post "/summarize", to: "demos#summarize"
  post "/classify",  to: "demos#classify"
end
