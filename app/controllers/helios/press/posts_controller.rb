module Helios
  module Press
    class PostsController < Helios::Press.configuration.public_parent_controller.constantize
      def index
        @posts = Post.published.reverse_sorted
      end

      def show
        @post = Post.published.find_by!(slug: params[:slug])
      end
    end
  end
end
