Rails.application.routes.draw do
  #get 'home', to: 'static_pages#home'
  root "static_pages#home" 
  get 'help', to: 'static_pages#help'
  get 'about', to: 'static_pages#about'
  get 'link', to: 'static_pages#link'
  #------------------------------------------------------
  # Administrator dashboard
  get 'admin',       to: 'admin#dashboard', as: 'admin_dashboard'
  get    'admin/posts',           to: 'admin#posts',              as: 'admin_posts'
  delete 'admin/posts/:id',       to: 'admin#destroy_post',       as: 'admin_post'
  delete 'admin/attachments/:id', to: 'admin#destroy_attachment', as: 'admin_attachment'
  #------------------------------------------------------
  # Administrator reports (add .csv to any report URL to export it)
  get 'admin/reports',        to: 'reports#index',       as: 'admin_reports'
  get 'admin/reports/master', to: 'reports#master',      as: 'master_report'
  get 'admin/reports/user',   to: 'reports#user_detail', as: 'user_detail_report'
  get 'admin/reports/posts',  to: 'reports#posts',       as: 'post_report'
  #------------------------------------------------------
  get 'users', to: 'users#index'
  get 'users/new', to: 'users#new', as: 'new_user'
  get 'users/:id', to: 'users#show', as: 'user'
  post 'users', to: 'users#create'  
  delete 'users/:id',to: 'users#destroy'
  get 'users/:id/edit', to: 'users#edit', as: 'edit_user'
  patch 'users/:id', to: 'users#update'
  #resources :users
  #------------------------------------------------------
  # Posts (nested under a user). Static segments come before :id.
  get    'users/:user_id/posts',          to: 'posts#index',   as: 'user_posts'
  get    'users/:user_id/posts/new',      to: 'posts#new',     as: 'new_user_post'
  post   'users/:user_id/posts',          to: 'posts#create'
  get    'users/:user_id/posts/:id',      to: 'posts#show',    as: 'user_post'
  get    'users/:user_id/posts/:id/edit', to: 'posts#edit',    as: 'edit_user_post'
  patch  'users/:user_id/posts/:id',      to: 'posts#update'
  put    'users/:user_id/posts/:id',      to: 'posts#update'
  delete 'users/:user_id/posts/:id',      to: 'posts#destroy', as: 'delete_post'
  #------------------------------------------------------
  # Attachments (nested under a post; listed on the post page)
  post   'users/:user_id/posts/:post_id/attachments',     to: 'attachments#create',  as: 'post_attachments'
  delete 'users/:user_id/posts/:post_id/attachments/:id', to: 'attachments#destroy', as: 'delete_attachment'
  #------------------------------------------------------
  # Address (one per user; shown on the profile page)
  get    'users/:user_id/address/new',  to: 'addresses#new',     as: 'new_user_address'
  post   'users/:user_id/address',      to: 'addresses#create',  as: 'user_address'
  get    'users/:user_id/address/edit', to: 'addresses#edit',    as: 'edit_user_address'
  patch  'users/:user_id/address',      to: 'addresses#update'
  put    'users/:user_id/address',      to: 'addresses#update'
  delete 'users/:user_id/address',      to: 'addresses#destroy'
  
  get "login", to: "sessions#new"
  post "login", to: "sessions#create"
  delete "logout", to: "sessions#destroy"
end
