class Api::V1::BaseController < ActionController::Base
    include Pundit::Authorization
    protect_from_forgery with: :null_session 
    before_action :authenticate_user!

end
