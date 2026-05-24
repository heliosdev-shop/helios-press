module Helios
  module Press
    module Admin
      class BaseController < Helios::Press.configuration.admin_parent_controller.constantize
      end
    end
  end
end
