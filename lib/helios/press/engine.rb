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

      # Adapt Post to helios-seo: supply the per-post social-share image. The
      # host app still provides site identity (site_name, site_url, author, ...)
      # and may override this resolver. Canonical URLs are left to helios-seo's
      # default ("{site_url}/{slug}"), which matches the public "get :slug" route
      # when the Public engine is mounted at root; hosts on a subpath set their
      # own `canonical_url`.
      initializer "helios_press.seo" do
        if defined?(Helios::Seo)
          Helios::Seo.configure do |seo|
            # Two-arg form: helios-seo passes the view context so we can build an
            # absolute ActiveStorage proxy URL for the share image.
            seo.image_resolver = ->(post, view) do
              post.respond_to?(:og_image_url) ? post.og_image_url(view: view) : nil
            end
          end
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
