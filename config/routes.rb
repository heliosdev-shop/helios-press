Helios::Press::Engine.routes.draw do
  namespace :admin do
    root to: "posts#index"
    resources :posts do
      resources :blocks, only: [:create, :update, :destroy] do
        collection do
          patch :reorder
        end
        resources :images, controller: "block_images", only: [:create, :update, :destroy] do
          collection do
            patch :reorder
          end
        end
      end
    end
  end

  namespace :api do
    resources :posts, only: [:create]
  end
end
