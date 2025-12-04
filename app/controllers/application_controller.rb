class ApplicationController < ActionController::Base
	include Rails.application.routes.url_helpers
  
  def after_sign_in_path_for(resource)
    main_app.api_v1_jobs_path
  end

  def after_sign_up_path_for(resource)
    main_app.api_v1_jobs_path
  end

  def after_sign_out_path_for(resource_or_scope)
    main_app.root_path
  end
end
