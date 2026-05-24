module Helios
  module Press
    class Configuration
      attr_accessor :admin_parent_controller,
                    :public_parent_controller,
                    :api_parent_controller,
                    :api_authentication,
                    :post_slug_prefix

      def initialize
        @admin_parent_controller = "ApplicationController"
        @public_parent_controller = "ApplicationController"
        @api_parent_controller = "ActionController::API"
        @api_authentication = nil
        @post_slug_prefix = nil
      end
    end
  end
end
