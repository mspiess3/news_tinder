class Users::RegistrationsController < Devise::RegistrationsController
  before_action :configure_sign_up_params, only: [ :create ]
  before_action :configure_account_update_params, only: [ :update ]

  protected

  def configure_sign_up_params
    devise_parameter_sanitizer.permit(:sign_up, keys: [ :username, :linkedin_url, :bio ])
  end

  def configure_account_update_params
    devise_parameter_sanitizer.permit(:account_update, keys: [ :username, :linkedin_url, :bio ])
  end

  def after_sign_up_path_for(resource)
    edit_preferences_path  # Redirect to preferences setup after signup
  end
end
