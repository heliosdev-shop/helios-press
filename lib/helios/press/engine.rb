module Helios
  module Press
    class Engine < ::Rails::Engine
      isolate_namespace Helios::Press

      initializer "helios_press.assets" do |app|
        app.config.assets.precompile += %w[helios/press/blocks.css] if app.config.respond_to?(:assets)
      end
    end
  end
end
