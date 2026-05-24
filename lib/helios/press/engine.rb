module Helios
  module Press
    class Engine < ::Rails::Engine
      isolate_namespace Helios::Press

      initializer "helios_press.assets" do |app|
        app.config.assets.precompile += %w[helios/press/blocks.css] if app.config.respond_to?(:assets)
      end

      initializer "helios_press.helpers" do
        ActiveSupport.on_load(:action_controller) do
          helper Rails.application.routes.url_helpers
        end
      end
    end

    module Admin
      class Engine < ::Rails::Engine
        engine_name "helios_press_admin"

        self.paths["config/routes.rb"] = "config/routes/admin.rb"

        initializer "helios_press_admin.helpers" do
          ActiveSupport.on_load(:action_controller) do
            helper Rails.application.routes.url_helpers
          end
        end
      end
    end

    module Public
      class Engine < ::Rails::Engine
        engine_name "helios_press_public"

        self.paths["config/routes.rb"] = "config/routes/public.rb"

        initializer "helios_press_public.helpers" do
          ActiveSupport.on_load(:action_controller) do
            helper Rails.application.routes.url_helpers
          end
        end
      end
    end

    module Api
      class Engine < ::Rails::Engine
        engine_name "helios_press_api"

        self.paths["config/routes.rb"] = "config/routes/api.rb"
      end
    end
  end
end
