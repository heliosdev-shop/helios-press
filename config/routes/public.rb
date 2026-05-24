Helios::Press::Public::Engine.routes.draw do
  scope module: "helios/press" do
    root to: "posts#index"
    get ":slug", to: "posts#show", as: :post
  end
end
