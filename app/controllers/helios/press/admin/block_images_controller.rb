module Helios
  module Press
    module Admin
      class BlockImagesController < Helios::Press::Admin::BaseController
        before_action :set_post
        before_action :set_block
        before_action :set_block_image, only: [:update, :destroy]

        def create
          position = @block.block_images.maximum(:position).to_i + 1
          @block_image = @block.block_images.build(block_image_params)
          @block_image.position = position

          if @block_image.save
            respond_to do |format|
              format.turbo_stream do
                render turbo_stream: turbo_stream.replace(
                  "block-#{@block.id}",
                  partial: "helios/press/admin/blocks/block",
                  locals: { block: @block.reload, post: @post }
                )
              end
            end
          else
            head :unprocessable_entity
          end
        end

        def update
          if @block_image.update(block_image_params)
            head :ok
          else
            head :unprocessable_entity
          end
        end

        def destroy
          position = @block_image.position
          @block_image.destroy

          @block.block_images.where("position > ?", position).update_all("position = position - 1")

          head :ok
        end

        def reorder
          image_ids = params[:image_ids]
          image_ids.each_with_index do |image_id, index|
            @block.block_images.find(image_id).update_column(:position, index)
          end

          head :ok
        end

        private

        def set_post
          @post = Post.find(params[:post_id])
        end

        def set_block
          @block = @post.blocks.find(params[:block_id])
        end

        def set_block_image
          @block_image = @block.block_images.find(params[:id])
        end

        def block_image_params
          params.require(:block_image).permit(:file, :caption)
        end
      end
    end
  end
end
