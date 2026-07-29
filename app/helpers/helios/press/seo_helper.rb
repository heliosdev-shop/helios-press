module Helios
  module Press
    module SeoHelper
      # Full, canonical URL for a post using the mounted Public engine route
      # helper (not request.base_url + slug, which breaks when the engine is
      # mounted anywhere but root).
      def helios_press_canonical_url(post)
        helios_press_public.post_url(post.slug)
      end

      # Plain-text meta description, trimmed to a SERP-friendly length.
      def helios_press_meta_description(post)
        return nil if post.description.blank?

        post.description.to_s.squish.truncate(160)
      end

      # URL for the post's social-share image: the first attached image in the
      # first image block, resized to the OG-recommended 1200x630, falling back
      # to the configured default image.
      def helios_press_post_og_image_url(post)
        image_block = post.blocks.find do |b|
          b.block_type == "image_container" && b.block_images.any?
        end
        block_image = image_block&.block_images&.find { |bi| bi.file.attached? }

        if block_image
          url_for(block_image.file.variant(resize_to_limit: [ 1200, 630 ]))
        else
          Helios::Press.configuration.default_image_url
        end
      end
    end
  end
end
