module Helios
  module Press
    class PostsController < ::ApplicationController
      def show
        @post = Post.published.find_by!(slug: params[:slug])
      end
    end
  end
end
