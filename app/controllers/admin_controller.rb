class AdminController < ApplicationController
  RECENT_COUNT = 5

  before_action :require_login
  before_action :require_admin

  def dashboard
    @total_users            = User.count
    @total_posts            = Post.count
    @total_attachments      = Attachment.count
    @total_deleted_accounts = DeletedAccount.count

    @recent_users = User.order(created_at: :desc).limit(RECENT_COUNT)
    @recent_posts = Post.includes(:user).recent(RECENT_COUNT)
  end

  def posts
    column, direction = params[:sort].to_s.split('-')
    @posts = Post.includes(:user, :attachments)
                 .title_like(params[:q])
                 .attachment_named(params[:file])
    @posts = @posts.with_attachments    if params[:filter] == 'with_attachments'
    @posts = @posts.without_attachments if params[:filter] == 'without_attachments'
    @posts = @posts.sorted(column, direction)
  end

  def destroy_post
    post = Post.find_by(id: params[:id])
    if post&.destroy
      redirect_to admin_posts_path, notice: 'Post deleted successfully.', status: :see_other
    else
      redirect_to admin_posts_path, alert: 'Post not found.', status: :see_other
    end
  end

  def destroy_attachment
    attachment = Attachment.find_by(id: params[:id])
    if attachment&.destroy
      redirect_to admin_posts_path, notice: 'Attachment removed.', status: :see_other
    else
      redirect_to admin_posts_path, alert: 'Attachment not found.', status: :see_other
    end
  end
end
