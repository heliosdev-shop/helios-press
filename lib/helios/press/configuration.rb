module Helios
  module Press
    class Configuration
      attr_accessor :admin_parent_controller,
                    :public_parent_controller,
                    :api_parent_controller,
                    :api_authentication,
                    :post_slug_prefix,
                    :site_name,
                    :twitter_site,
                    :default_image_url

      def initialize
        @admin_parent_controller = "ApplicationController"
        @public_parent_controller = "ApplicationController"
        @api_parent_controller = "ActionController::API"
        @api_authentication = nil
        @post_slug_prefix = nil
        @site_name = nil
        @twitter_site = nil
        @default_image_url = nil
      end
    end
  end
end
