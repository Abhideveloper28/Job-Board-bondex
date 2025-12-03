class Api::V1::Auth::SessionsController < ApplicationController
  skip_before_action :verify_authenticity_token

  def create
    user = User.find_for_database_authentication(email: params[:email])
    if user&.valid_password?(params[:password])
      token = JwtService.encode(user_id: user.id)
      render json: { token: token, user: user.as_json(only: [:id, :email, :role]) }
    else
      render json: { error: "Invalid credentials" }, status: :unauthorized
    end
  end

  def destroy
    render json: { message: "Logged out successfully" }, status: :ok
  end

end
