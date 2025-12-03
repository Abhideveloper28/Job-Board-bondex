class Api::V1::Auth::RegistrationsController < ApplicationController
  skip_before_action :verify_authenticity_token

  def create
    user = User.new(user_params)
    if user.save
      token = JwtService.encode(user_id: user.id)
      render json: { message: "Account created successfully", token: token, user: user.slice(:id, :email, :name, :role) }
    else
      render json: { errors: user.errors.full_messages }, status: :unprocessable_entity
    end
  end

  private

  def user_params
    params.require(:user).permit(:name, :email, :password, :password_confirmation, :role)
  end
end
