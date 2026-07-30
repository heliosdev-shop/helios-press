module Helios
  module Press
    class Post < ActiveRecord::Base
      self.table_name = "helios_press_posts"

      # Optional explicit social-share image. When set it overrides the banner;
      # otherwise the post's banner (first image block) is used. See #og_image_url.
      has_one_attached :og_image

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

      # Absolute URL for the post's social-share image, sized to the OG-
      # recommended 1200x630. Prefers the explicit `og_image` override, then
      # falls back to the post's banner (the first attached image block). Returns
      # nil when neither exists, so helios-seo can fall back to its site-wide
      # default.
      #
      # `view` is the ActionView context helios-seo passes into the resolver. We
      # use `view.polymorphic_url` so the result is the stable ActiveStorage
      # proxy/redirect URL (per the app's resolve_model_to_route) — absolute,
      # using the request host — NOT the short-lived signed service URL that
      # `.url` returns. Degrades to nil on any failure (e.g. no view context).
      def og_image_url(view: nil)
        attachment = og_image.attached? ? og_image : banner_image
        return nil unless attachment && view

        variant = attachment.variant(resize_to_limit: [ 1200, 630 ])
        view.polymorphic_url(variant)
      rescue StandardError
        nil
      end

      private

      # The post's banner: the first attached image in the first image block.
      def banner_image
        image_block = blocks.detect do |block|
          block.block_type == "image_container" && block.block_images.any?
        end
        image_block&.block_images&.detect { |bi| bi.file.attached? }&.file
      end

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
