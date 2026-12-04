class UsersController < ApplicationController
  before_action :require_login, except: [:new, :create]
  before_action :require_admin, only: [:index]
  before_action :set_user, only: [:show, :edit, :update, :destroy]
  before_action :authorize_user, only: [:show, :edit, :update, :destroy]

  def index
    column, direction = params[:sort].to_s.split('-')
    @users = User.search(params[:q]).sorted(column, direction)
  end

  def new
    @user = User.new
  end

  def create
    @user = User.new(user_params)

    if @user.save
      if current_user&.admin?
        redirect_to user_path(@user), notice: "User created successfully."
      else
        reset_session
        session[:user_id] = @user.id

        redirect_to user_path(@user), notice: "Account created successfully."
      end
    else
      render :new, status: :unprocessable_entity
    end
  end

  def show
  end

  def edit
  end

  def update
    attributes = user_params

    # Keep the existing password if no new password is entered.
    if attributes[:password].blank? && attributes[:password_confirmation].blank?
      attributes.delete(:password)
      attributes.delete(:password_confirmation)
    end

    if @user.update(attributes)
      redirect_to user_path(@user), notice: "Profile updated successfully."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    own_account = current_user == @user

    if @user.destroy
      if own_account
        reset_session
        redirect_to root_path, notice: "Account deleted successfully.",
                               status: :see_other
      else
        redirect_to users_path, notice: "User deleted successfully.",
                                status: :see_other
      end
    else
      redirect_to user_path(@user), alert: "Unable to delete account."
    end
  end

  private

  def set_user
    @user = User.find_by(id: params[:id])

    unless @user
      redirect_to root_path, alert: "User not found."
    end
  end

  def authorize_user
    unless current_user == @user || current_user.admin?
      redirect_to root_path, alert: "Access denied."
    end
  end

  def user_params
    params.require(:user).permit(
      :name,
      :username,
      :email,
      :phone,
      :title,
      :password,
      :password_confirmation,
      :profile_picture
    )
  end
end