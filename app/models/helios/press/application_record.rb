module Helios
  module Press
    class ApplicationRecord < ActiveRecord::Base
      self.abstract_class = true
    end
  end
end
