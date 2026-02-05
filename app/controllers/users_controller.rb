class UsersController < ApplicationController
  before_action :set_user, only: %i[show update destroy]

  def index
    @users = policy_scope(User)
    authorize User

    render json: @users, status: :ok
  end

  def show
    if @user
      authorize @user
      render json: @user, status: :ok
    else
      render json: { message: "User not found" }, status: :not_found
    end
  end

  def create
    @user = User.new(user_params)
    authorize @user

    if @user.save
      render json: @user, status: :created
    else
      render json: { message: "The following issues prevented the user creation: #{@user.errors.full_messages}" }, status: :unprocessable_entity
    end
  end

  def update
    unless @user
      render json: { message: "User not found" }, status: :not_found
      return
    end

    authorize @user

    if @user.update(user_params)
      render json: @user.reload, status: :ok
    else
      render json: { message: "The following issues prevented the user update: #{@user.errors.full_messages}" }, status: :unprocessable_entity
    end
  end

  def destroy
    unless @user
      render json: { message: "User not found" }, status: :not_found
      return
    end

    authorize @user

    if @user.destroy
      render json: { message: "User successfully deleted" }, status: :ok
    else
      render json: { message: "The following issues prevented the user removal: #{@user.errors.full_messages}" }, status: :unprocessable_entity
    end
  end

  private

  def set_user
    @user = User.find_by(id: params[:id])
  end

  def user_params
    params.require(:user).permit(:email_address, :password, :password_confirmation, :user_type)
  end
end
