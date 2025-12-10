class ProfilesController < ApplicationController
  before_action :authenticate_user!
  
  def show
    # If an ID is provided, show that user's profile; otherwise show current user's profile
    if params[:id].present?
      @user = User.find(params[:id])
      @viewing_other_user = true
    else
      @user = current_user
      @viewing_other_user = false
    end
    
    @user_preference = @user.user_preference || @user.create_user_preference
    @minimum_password_length = Devise.password_length.min
  end
end

