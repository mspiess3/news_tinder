class Users::SessionsController < Devise::SessionsController
  def after_sign_in_path_for(resource)
    swipe_articles_path  # Redirect to swipe page after sign in
  end
  
  def after_sign_out_path_for(resource_or_scope)
    root_path  # Redirect to home page after sign out
  end
end

