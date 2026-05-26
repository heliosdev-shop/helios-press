# frozen_string_literal: true

require "net/http"
require "nokogiri"
require "uri"
require "digest"

module Helios
  module Press
    # Downloads remote images referenced in ingested post HTML, stores them via
    # ActiveStorage, and rewrites the body HTML so <img> src attributes point at
    # locally-hosted ActiveStorage proxy URLs.
    #
    # Supports two modes:
    #   1. Explicit references: src="helios://image/<reference_key>" paired with
    #      an images_payload array containing download URLs.
    #   2. Auto-import: any remaining src="https://..." URLs are downloaded,
    #      deduplicated by a SHA256 of the URL path.
    class ImageIngestor
      class FetchError < StandardError; end

      MAX_BYTES = 15.megabytes

      def initialize(post)
        @post = post
      end

      # images_payload: Array of Hashes
      #   [{ "reference_key" => "abc123", "url" => "https://...", "alt" => "...", "caption" => "..." }]
      def call(body_html:, images_payload: [])
        ensure_text_block!
        upsert_inline_images(images_payload)
        rewritten = rewrite_body_html(body_html)
        text_block.content = rewritten
        text_block.save!
        rewritten
      end

      private

      attr_reader :post

      def text_block
        @text_block ||= post.blocks.find_by(block_type: "text") ||
                        post.blocks.build(block_type: "text", position: 0)
      end

      def ensure_text_block!
        text_block # trigger lazy init
      end

      def image_block
        @image_block ||= post.blocks.find_by(block_type: "image_container") ||
                         post.blocks.create!(block_type: "image_container", position: 1)
      end

      def upsert_inline_images(payload)
        return if payload.blank?

        payload.each do |entry|
          key = entry["reference_key"].presence
          next unless key

          bi = image_block.block_images.find_or_initialize_by(reference_key: key)
          bi.caption = entry["caption"].to_s if entry["caption"].present?
          bi.position ||= (image_block.block_images.maximum(:position) || 0) + 1

          if bi.file.attached?
            bi.save! if bi.changed?
            next
          end

          blob = fetch_as_blob(entry["url"])
          unless blob
            Rails.logger.warn("Helios::Press::ImageIngestor: skipping #{key} — blob fetch failed")
            next
          end

          bi.file.attach(blob)
          bi.save!
        end
      end

      def rewrite_body_html(html)
        return html if html.blank?

        doc = Nokogiri::HTML.fragment(html)
        doc.css("img").each do |img|
          src = img["src"].to_s

          if src.start_with?("helios://image/")
            key = src.delete_prefix("helios://image/")
            bi = image_block.block_images.find_by(reference_key: key)
            next unless bi&.file&.attached?

            img["src"] = proxy_path(bi.file)
            img["alt"] = bi.caption if bi.caption.present? && img["alt"].blank?
          elsif src.match?(%r{\Ahttps?://}i)
            bi = import_remote_image(src, alt: img["alt"].to_s)
            next unless bi&.file&.attached?

            img["src"] = proxy_path(bi.file)
          end
        end

        doc.to_html
      end

      def import_remote_image(url, alt: "")
        uri = URI.parse(url)
        key = "auto_#{Digest::SHA256.hexdigest(uri.path.to_s)[0, 16]}"

        bi = image_block.block_images.find_or_initialize_by(reference_key: key)
        bi.caption = alt if alt.present? && bi.caption.blank?
        bi.position ||= (image_block.block_images.maximum(:position) || 0) + 1

        if bi.file.attached?
          bi.save! if bi.changed?
          return bi
        end

        blob = fetch_as_blob(url)
        unless blob
          Rails.logger.warn("Helios::Press::ImageIngestor: skipping remote image #{url} — blob fetch failed")
          return nil
        end

        bi.file.attach(blob)
        bi.save!
        bi
      rescue StandardError => e
        Rails.logger.error("Helios::Press::ImageIngestor: failed to import #{url} — #{e.class}: #{e.message}")
        nil
      end

      def proxy_path(attachment)
        Rails.application.routes.url_helpers.rails_storage_proxy_path(attachment, only_path: true)
      end

      def fetch_as_blob(url)
        uri = URI.parse(url)
        return nil unless uri.is_a?(URI::HTTP) || uri.is_a?(URI::HTTPS)

        response = Net::HTTP.start(uri.host, uri.port, use_ssl: uri.scheme == "https") do |http|
          http.open_timeout = 10
          http.read_timeout = 30
          http.request(Net::HTTP::Get.new(uri))
        end

        raise FetchError, "HTTP #{response.code} fetching #{url}" unless response.is_a?(Net::HTTPSuccess)
        raise FetchError, "Image too large: #{response.body.bytesize}" if response.body.bytesize > MAX_BYTES

        filename = File.basename(uri.path.presence || "image")
        filename = "image.jpg" if filename.blank? || filename == "/"

        ActiveStorage::Blob.create_and_upload!(
          io: StringIO.new(response.body),
          filename: filename,
          content_type: response["content-type"] || "application/octet-stream"
        )
      rescue StandardError => e
        Rails.logger.error("Helios::Press::ImageIngestor: failed to fetch #{url} — #{e.class}: #{e.message}")
        nil
      end
    end
  end
end
