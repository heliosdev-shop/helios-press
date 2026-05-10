module Helios
  module Press
    class BlockImage < ActiveRecord::Base
      self.table_name = "helios_press_block_images"

      belongs_to :block, class_name: "Helios::Press::Block", touch: true

      has_one_attached :file

      validates :position, presence: true, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
      validates :file, presence: true

      acts_as_list scope: :block
    end
  end
end
