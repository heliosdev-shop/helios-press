module Helios
  module Press
    module Api
      class PostsController < Helios::Press::Api::BaseController
        # POST /api/v1/posts
        # Upsert a post by external_id. Payload shape:
        # {
        #   "external_id":       "helios-blog-post-draft-4821",
        #   "title":             "...",
        #   "slug":              "...",
        #   "keywords":          "...",
        #   "description":       "...",
        #   "body_html":         "...",
        #   "published":         true
        # }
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

          # If body_html is provided, create/update a single text block with the content
          if params[:body_html].present?
            if post.persisted?
              # Update or create the first text block
              text_block = post.blocks.find_by(block_type: "text") || post.blocks.build(block_type: "text", position: 0)
              text_block.content = params[:body_html]
            else
              post.blocks.build(block_type: "text", position: 0, content: params[:body_html])
            end
          end

          post.save!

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
