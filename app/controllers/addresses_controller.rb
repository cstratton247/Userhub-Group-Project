class AddressesController < ApplicationController
  include UserScoped

  before_action :redirect_if_address_exists, only: %i[new create]
  before_action :set_address, only: %i[edit update destroy]

  def new
    @address = Address.new(user_id: @user.id)
  end

  def create
    @address = Address.new(address_params.merge(user_id: @user.id))
    if @address.save
      redirect_to user_path(@user), notice: 'Address was successfully saved.'
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit; end

  def update
    if @address.update(address_params)
      redirect_to user_path(@user), notice: 'Address was successfully updated.'
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @address.destroy
    redirect_to user_path(@user), notice: 'Address removed.'
  end

  private

  def redirect_if_address_exists
    return unless @user.address

    redirect_to edit_user_address_path(@user), notice: 'This user already has an address; edit it here.'
  end

  def set_address
    @address = @user.address
    return if @address

    redirect_to new_user_address_path(@user), alert: 'No address yet; please add one.'
  end

  def address_params
    params.require(:address).permit(:street, :city, :state)
  end
end
