class ProfilesController < ApplicationController
  before_action :authenticate_user!
  
  def show
    @user = current_user
    @user_preference = current_user.user_preference || current_user.create_user_preference
    @minimum_password_length = Devise.password_length.min
  end
end

