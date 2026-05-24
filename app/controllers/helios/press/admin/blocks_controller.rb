module Helios
  module Press
    module Admin
      class BlocksController < Helios::Press::Admin::BaseController
        before_action :set_post
        before_action :set_block, only: [:update, :destroy]

        def create
          target_position = block_params[:position].to_i

          # Shift positions of blocks at and after the new position
          @post.blocks.where("position >= ?", target_position).update_all("position = position + 1")

          @block = @post.blocks.build(block_params.except(:position))
          @block.position = target_position

          if @block.save
            # Handle image uploads for image_container blocks
            if @block.image_container? && params[:images].present?
              params[:images].each do |key, image_data|
                file = image_data[:file]
                next unless file.present?

                position = key.to_i
                block_image = @block.block_images.build(position: position)
                block_image.file.attach(file)
                block_image.save!
              end
            end

            # Handle video upload for video_container blocks (when helios-videos is present)
            if @block.video_container? && params[:video_signed_id].present? && Helios::Press.videos_enabled?
              video = Helios::Videos.video_class.new(name: params[:video_name], block: @block)
              video.video_file.attach(params[:video_signed_id])
              video.save!
            end

            respond_to do |format|
              format.turbo_stream do
                render turbo_stream: turbo_stream.replace(
                  "blocks-container",
                  partial: "helios/press/admin/posts/blocks_container",
                  locals: { post: @post.reload }
                )
              end
            end
          else
            head :unprocessable_entity
          end
        end

        def update
          if @block.update(block_params)
            respond_to do |format|
              format.turbo_stream do
                render turbo_stream: turbo_stream.replace(
                  "block-#{@block.id}",
                  partial: "helios/press/admin/blocks/block",
                  locals: { block: @block, post: @post }
                )
              end
              format.html { head :ok }
            end
          else
            head :unprocessable_entity
          end
        end

        def destroy
          position = @block.position
          @block.destroy

          @post.blocks.where("position > ?", position).update_all("position = position - 1")

          head :ok
        end

        def reorder
          block_ids = params[:block_ids]
          block_ids.each_with_index do |block_id, index|
            @post.blocks.find(block_id).update_column(:position, index)
          end

          head :ok
        end

        private

        def set_post
          @post = Post.find(params[:post_id])
        end

        def set_block
          @block = @post.blocks.find(params[:id])
        end

        def block_params
          params.require(:block).permit(:block_type, :position, :content, :columns)
        end
      end
    end
  end
end
