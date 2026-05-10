module Helios
  module Press
    module Api
      class BaseController < ActionController::API
        before_action :authenticate_ingest!

        private

        def authenticate_ingest!
          auth_proc = Helios::Press.configuration.api_authentication
          if auth_proc
            auth_proc.call(self)
          else
            # Default: check X-API-Key header against BLOG_INGEST_API_KEY env var
            expected = ENV["BLOG_INGEST_API_KEY"]
            provided = request.headers["X-API-Key"]
            return if expected.present? && ActiveSupport::SecurityUtils.secure_compare(expected, provided.to_s)

            render json: { error: "unauthorized" }, status: :unauthorized
          end
        end
      end
    end
  end
end
