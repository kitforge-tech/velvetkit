Rails.application.routes.draw do
  root "pages#home"
  get "examples", to: "pages#examples", as: :examples
  mount DailyGoods::Engine, at: "/examples/store", as: :daily_goods
  mount Helio::Engine, at: "/examples/dashboard", as: :helio
  mount Pinhole::Engine, at: "/examples/photos", as: :pinhole

  get "sitemap.xml", to: "discovery#sitemap", as: :sitemap, format: false
  get "robots.txt", to: "discovery#robots", as: :robots, format: false

  # For AI agents: https://llmstxt.org
  get "llms.txt", to: "llms#index", as: :llms, format: false
  get "llms-full.txt", to: "llms#full", as: :llms_full, format: false

  get "docs", to: "docs#show", as: :docs, defaults: { page: "getting_started" }, constraints: { format: /html|md/ }
  get "docs/charts", to: "charts#show", as: :charts, defaults: { page: "overview" }, constraints: { format: /html|md/ }
  get "docs/charts/:page", to: "charts#show", as: :chart_doc,
                           constraints: { page: Regexp.union(ChartsController::PAGES.keys.excluding("overview")), format: /html|md/ }
  get "docs/components", to: "components#index", as: :components
  get "docs/components/:id", to: "components#show", as: :component, constraints: { format: /html|md/ }
  post "docs/forms/sign_in", to: "form_demos#sign_in", as: :form_demo_sign_in
  post "docs/forms/invitation", to: "form_demos#invitation", as: :form_demo_invitation
  post "docs/stepper/signup", to: "stepper_demos#create", as: :stepper_demo
  get "docs/:page", to: "docs#show", as: :doc, constraints: { page: Regexp.union(DocsController::PAGES.keys), format: /html|md/ }

  get "demo/rows", to: "demo_rows#index", as: :demo_rows, defaults: { format: :json }
  get "demo/customers", to: "demo_options#index", as: :demo_customers, defaults: { format: :json }
  get "demo/search", to: "demo_options#search", as: :demo_search, defaults: { format: :json }
  post "demo/scans", to: "demo_scans#create", as: :demo_scans
  patch "demo/table", to: "demo_table#update", as: :demo_table
  patch "demo/positions", to: "demo_table#positions", as: :demo_positions
  # Where Active Storage's browser code sends direct uploads, so the File
  # Field demo works as in an app; DemoUploadsController keeps nothing.
  post "rails/active_storage/direct_uploads", to: "demo_uploads#create", as: :rails_direct_uploads
  put "demo/uploads/:key", to: "demo_uploads#update", as: :demo_upload

  mount Lookbook::Engine, at: "/lookbook"

  get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  get "up" => "rails/health#show", as: :rails_health_check
end
