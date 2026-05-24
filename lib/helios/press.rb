require "helios/press/version"
require "helios/press/engine"
require "helios/press/configuration"
require "acts_as_list"
require "helios-videos"
require "helios-sitemap"

module Helios
  module Press
    class << self
      def configuration
        @configuration ||= Configuration.new
      end

      def configure
        yield(configuration)
      end

      def videos_enabled?
        defined?(Helios::Videos)
      end
    end
  end
end
