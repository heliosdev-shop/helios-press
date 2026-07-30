module Helios
  module Press
    module Admin
      class PostsController < Helios::Press::Admin::BaseController
        before_action :set_post, only: [:edit, :update, :destroy]

        def index
          @posts = Post.reverse_sorted

          if params[:search].present?
            search_term = "%#{params[:search]}%"
            @posts = @posts.where("name ILIKE ? OR keywords ILIKE ?", search_term, search_term)
          end

          @posts = @posts.order(created_at: :desc)
        end

        def new
          @post = Post.new
        end

        def create
          @post = Post.new(post_params)

          if @post.save
            redirect_to helios_press_admin.edit_post_path(@post), notice: "Post was successfully created."
          else
            render :new, status: :unprocessable_entity
          end
        end

        def edit
        end

        def update
          if params[:publish].present?
            update_params = post_params.merge(published: true)
            success_message = "Post was successfully published."
          else
            update_params = post_params
            success_message = "Post was successfully updated."
          end

          if @post.update(update_params)
            redirect_to helios_press_admin.edit_post_path(@post), notice: success_message
          else
            render :edit, status: :unprocessable_entity
          end
        end

        def destroy
          @post.destroy
          redirect_to helios_press_admin.posts_path, notice: "Post was successfully deleted."
        end

        private

        def set_post
          @post = Post.find(params[:id])
        end

        def post_params
          params.require(:post).permit(:name, :published, :slug, :keywords, :description, :og_image)
        end

        def helios_press_admin
          Helios::Press::Admin::Engine.routes.url_helpers
        end
      end
    end
  end
end
