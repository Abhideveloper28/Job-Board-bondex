class Api::V1::BaseController < ActionController::Base
    include Pundit::Authorization
    protect_from_forgery with: :null_session 
    before_action :force_json

    before_action :authenticate_user!, unless: :public_endpoint?

    private

    # Allow unauthenticated access for public endpoints
    def public_endpoint?
      controller_name == "jobs" && action_name.in?(%w[index show])
    end

    def require_employer!
      render json: { error: "Only employers can perform this action" }, status: 403 unless current_user&.employer?
    end

    def force_json
      request.format = :json if request.path.start_with?("/api")
    end

end
