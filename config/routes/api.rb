Helios::Press::Api::Engine.routes.draw do
  scope module: "helios/press/api" do
    resources :posts, only: [:create]
  end
end
