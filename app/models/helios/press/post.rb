module Helios
  module Press
    class Post < ActiveRecord::Base
      self.table_name = "helios_press_posts"

      has_many :blocks, -> { order(position: :asc) },
               class_name: "Helios::Press::Block",
               foreign_key: :post_id,
               dependent: :destroy

      accepts_nested_attributes_for :blocks, allow_destroy: true

      validates :name, presence: true
      validates :slug, presence: true, uniqueness: true

      before_validation :generate_slug, if: -> { name.present? && (slug.blank? || name_changed?) }

      scope :published, -> { where(published: true) }
      scope :reverse_sorted, -> { order(updated_at: :desc) }

      private

      def generate_slug
        prefix = Helios::Press.configuration.post_slug_prefix
        base_slug = name.parameterize
        base_slug = "#{prefix}#{base_slug}" if prefix.present?
        candidate_slug = base_slug
        counter = 1

        while self.class.where(slug: candidate_slug).where.not(id: id).exists?
          candidate_slug = "#{base_slug}-#{counter}"
          counter += 1
        end

        self.slug = candidate_slug
      end
    end
  end
end
