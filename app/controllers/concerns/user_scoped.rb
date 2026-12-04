# Shared by every controller nested under /users/:user_id (posts, attachments,
# addresses). Requires login, loads the owning user, and only lets that user
# or an administrator through.
module UserScoped
  extend ActiveSupport::Concern

  included do
    before_action :require_login
    before_action :set_user
    before_action :authorize_owner!
  end

  private

  def set_user
    @user = User.find_by(id: params[:user_id])
    return if @user

    redirect_to root_path, alert: 'User not found.'
  end

  def authorize_owner!
    return if current_user == @user || current_user&.admin?

    redirect_to root_path, alert: 'Access denied.'
  end
end
