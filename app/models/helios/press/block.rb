module Helios
  module Press
    class Block < ActiveRecord::Base
      self.table_name = "helios_press_blocks"

      belongs_to :post, class_name: "Helios::Press::Post", touch: true

      has_rich_text :content
      has_many :block_images, -> { order(position: :asc) },
               class_name: "Helios::Press::BlockImage",
               foreign_key: :block_id,
               dependent: :destroy

      BLOCK_TYPES = %w[text image_container video_container].freeze

      validates :block_type, presence: true, inclusion: { in: BLOCK_TYPES }
      validates :position, presence: true, numericality: { only_integer: true, greater_than_or_equal_to: 0 }

      acts_as_list scope: :post

      def text?
        block_type == "text"
      end

      def image_container?
        block_type == "image_container"
      end

      def video_container?
        block_type == "video_container"
      end
    end
  end
end
