class PostsController < ApplicationController
  PER_PAGE = 5

  before_action :set_post, only: %i[show edit update destroy]

  def index
    @page = [params[:page].to_i, 1].max
    scope = Post.includes(:client).order(created_at: :desc)

    @total_pages = [ (scope.count.to_f / PER_PAGE).ceil, 1 ].max
    @posts = scope.limit(PER_PAGE).offset((@page - 1) * PER_PAGE)

    respond_to do |format|
      format.html
      format.json do
        render json: {
          page: @page,
          total_pages: @total_pages,
          per_page: PER_PAGE,
          posts: @posts.map { |post|
            {
              id: post.id,
              post_url: post_path(post),
              title: post.title,
              body: post.body.to_s.truncate(120),
              client_name: post.client.name,
              client_url: client_path(post.client),
              created_at: post.created_at.iso8601
            }
          }
        }
      end
    end
  end

  def show
  end

  def new
    @post = Post.new
  end

  def edit
  end

  def create
    @post = Post.new(post_params)

    if @post.save
      redirect_to @post, notice: "Post was successfully created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def update
    if @post.update(post_params)
      redirect_to @post, notice: "Post was successfully updated.", status: :see_other
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @post.destroy!
    redirect_to posts_path, notice: "Post was successfully destroyed.", status: :see_other
  end

  private

  def set_post
    @post = Post.find(params.expect(:id))
  end

  def post_params
    params.expect(post: [ :title, :body, :client_id ])
  end
end
