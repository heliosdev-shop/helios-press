module Helios
  module Press
    module Api
      class PostsController < Helios::Press::Api::BaseController
        # POST /api/press/posts
        # Upsert a post by external_id. Payload shape:
        # {
        #   "external_id":       "helios-blog-post-draft-4821",
        #   "title":             "...",
        #   "slug":              "...",
        #   "keywords":          "...",
        #   "description":       "...",
        #   "body_html":         "<p>Content with <img src=\"https://...\"> tags...</p>",
        #   "published":         true,
        #   "images":            [
        #     { "reference_key": "hero1", "url": "https://...", "alt": "...", "caption": "..." }
        #   ]
        # }
        #
        # Images in body_html are automatically downloaded, stored via ActiveStorage,
        # and their src attributes rewritten to local proxy URLs. Two modes:
        #   1. Explicit: use src="helios://image/<reference_key>" in body_html and
        #      provide the download URL in the images array.
        #   2. Auto: any src="https://..." in body_html is downloaded automatically.
        def create
          external_id = params[:external_id].to_s
          return render json: { error: "external_id is required" }, status: :bad_request if external_id.blank?

          post = Post.find_or_initialize_by(external_id: external_id)

          post.assign_attributes(
            name: params[:title],
            slug: params[:slug].presence,
            keywords: params[:keywords],
            description: params[:description],
            published: ActiveModel::Type::Boolean.new.cast(params[:published])
          )

          post.save!

          if params[:body_html].present?
            ingestor = ImageIngestor.new(post)
            ingestor.call(
              body_html: params[:body_html],
              images_payload: params[:images] || []
            )
          end

          render json: {
            ok: true,
            id: post.id,
            slug: post.slug
          }, status: :ok
        rescue ActiveRecord::RecordInvalid => e
          render json: { errors: e.record.errors.full_messages }, status: :unprocessable_entity
        end
      end
    end
  end
end
