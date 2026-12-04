class AttachmentsController < ApplicationController
  include UserScoped

  before_action :set_post

  # Records the picked file's name, type and size (the file bytes themselves
  # are not stored). See the note in the PR / README if real uploads are needed.
  def create
    upload = params.dig(:attachment, :file)

    unless upload.respond_to?(:original_filename)
      @attachment = Attachment.new(post_id: @post.id)
      flash.now[:alert] = 'Please choose a file to attach.'
      return render 'posts/show', status: :unprocessable_entity
    end

    @attachment = Attachment.new(
      post_id:   @post.id,
      file_name: upload.original_filename,
      file_type: upload.content_type,
      file_size: upload.size
    )

    if @attachment.save
      redirect_to user_post_path(@user, @post), notice: 'Attachment added.'
    else
      render 'posts/show', status: :unprocessable_entity
    end
  end

  def destroy
    attachment = @post.attachments.find_by(id: params[:id])
    if attachment&.destroy
      redirect_to user_post_path(@user, @post), notice: 'Attachment removed.'
    else
      redirect_to user_post_path(@user, @post), alert: 'Attachment not found.'
    end
  end

  private

  def set_post
    @post = @user.posts.find_by(id: params[:post_id])
    return if @post

    redirect_to user_posts_path(@user), alert: 'Post not found.'
  end
end
