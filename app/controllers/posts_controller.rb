class PostsController < ApplicationController
  include UserScoped

  before_action :set_post, only: %i[show edit update destroy]

  def index
    column, direction = params[:sort].to_s.split('-')
    @posts = @user.posts.includes(:attachments).title_like(params[:q])
    @posts = @posts.with_attachments    if params[:filter] == 'with_attachments'
    @posts = @posts.without_attachments if params[:filter] == 'without_attachments'
    @posts = @posts.sorted(column, direction)
  end

  def show
    @attachment = Attachment.new(post_id: @post.id)
  end

  def new
    @post = @user.posts.build
  end

  def create
    @post = @user.posts.build(post_params)
    if @post.save
      redirect_to user_post_path(@user, @post), notice: 'Post was successfully created.'
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit; end

  def update
    if @post.update(post_params)
      redirect_to user_post_path(@user, @post), notice: 'Post was successfully updated.'
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    if @post.destroy
      redirect_to user_posts_path(@user), notice: 'Post deleted successfully.'
    else
      redirect_to user_posts_path(@user), alert: 'Failed to delete the post.'
    end
  end

  private

  def set_post
    @post = @user.posts.find_by(id: params[:id])
    return if @post

    redirect_to user_posts_path(@user), alert: 'Post not found.'
  end

  # Strong parameters: user_id is never accepted from the form.
  def post_params
    params.require(:post).permit(:title, :content)
  end
end
