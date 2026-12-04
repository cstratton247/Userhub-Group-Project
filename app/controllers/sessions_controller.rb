class SessionsController < ApplicationController
  def new
  end

  def create
    email = params[:email].to_s.strip.downcase
    user = User.find_by(email: email)

    if user && user.authenticate(params[:password].to_s)
      reset_session
      session[:user_id] = user.id

      destination = user.admin? ? admin_dashboard_path : user_path(user)
      redirect_to destination, notice: "Logged in successfully."
    else
      flash.now[:alert] = "Invalid email or password."
      render :new, status: :unprocessable_entity
    end
  end

  def destroy
    reset_session
    redirect_to login_path, notice: "Logged out successfully.",
                            status: :see_other
  end
end