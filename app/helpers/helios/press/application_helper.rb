module Helios
  module Press
    module ApplicationHelper
      # Processes ActionText content to add target="_blank" to external links
      def helios_press_process_rich_text_links(rich_text_content)
        return "" if rich_text_content.blank?

        html = rich_text_content.to_s
        doc = Nokogiri::HTML.fragment(html)

        doc.css("a").each do |link|
          href = link["href"]
          next if href.blank?

          if helios_press_external_link?(href)
            link["target"] = "_blank"
            link["rel"] = "noopener noreferrer"
          end
        end

        doc.to_html.html_safe
      end

      private

      def helios_press_external_link?(href)
        return false if href.start_with?("/", "#")

        begin
          uri = URI.parse(href)
          return false if uri.host.nil?
          uri.host != request.host
        rescue URI::InvalidURIError
          false
        end
      end
    end
  end
end
