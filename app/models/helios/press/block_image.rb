module Helios
  module Press
    class BlockImage < ActiveRecord::Base
      self.table_name = "helios_press_block_images"

      belongs_to :block, class_name: "Helios::Press::Block", touch: true

      has_one_attached :file

      validates :position, presence: true, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
      validates :file, presence: true, unless: :reference_key?

      def reference_key?
        reference_key.present?
      end

      acts_as_list scope: :block

      DOCUMENT_CONTENT_TYPES = %w[
        application/pdf
        application/msword
        application/vnd.openxmlformats-officedocument.wordprocessingml.document
      ].freeze

      def svg?
        file.attached? && file.content_type == "image/svg+xml"
      end

      def document?
        file.attached? && DOCUMENT_CONTENT_TYPES.include?(file.content_type)
      end

      def variable?
        file.attached? && file.variable?
      end
    end
  end
end
