class Api::V1::AuthController < Api::V1::BaseController
  skip_before_action :authenticate_api_user
  skip_before_action :verify_authenticity_token

  def login
    user = User.find_by(email: params[:email])

    if user&.valid_password?(params[:password])
      token = JsonWebToken.encode({ user_id: user.id, role: user.role })

      render json: {
        token: token,
        user: {
          id: user.id,
          email: user.email,
          role: user.role
        }
      }, status: :ok
    else
      render json: { error: "Invalid credentials" }, status: :unauthorized
    end
  end
end
