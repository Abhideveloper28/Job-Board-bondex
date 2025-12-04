class Api::V1::BaseController < ActionController::Base
  protect_from_forgery with: :null_session
  before_action :force_json
  before_action :authenticate_api_user, unless: :public_endpoint?

  include Pundit::Authorization

  private

  def authenticate_api_user
    header = request.headers["Authorization"]
    token = header.split(" ").last if header.present?

    decoded = JsonWebToken.decode(token)

    if decoded.present?
      @current_user = User.find(decoded[:user_id])
    else
      render json: { error: "Unauthorized" }, status: :unauthorized
    end
  end

  def public_endpoint?
    controller_name == "jobs" && action_name.in?(%w[index show])
  end

  def force_json
    request.format = :json if request.path.start_with?("/api")
  end

  def require_employer!
      render json: { error: "Only employers can perform this action" }, status: 403 unless current_user&.employer?
    end

end
