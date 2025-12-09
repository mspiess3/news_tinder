class PreferencesController < ApplicationController
  before_action :authenticate_user!
  before_action :set_user_preference
  
  def edit
  end
  
  def update
    if @user_preference.update(preference_params)
      redirect_to swipe_articles_path, notice: 'Preferences updated successfully!'
    else
      render :edit, status: :unprocessable_entity
    end
  end
  
  private
  
  def set_user_preference
    @user_preference = current_user.user_preference || current_user.create_user_preference
  end
  
  def preference_params
    # Build preference_vector hash from form params
    permitted = params.require(:user_preference).permit(NewsArticle::CATEGORIES.map(&:to_sym))
    preference_vector = NewsArticle::CATEGORIES.each_with_object({}) do |category, hash|
      value = permitted[category.to_sym]
      hash[category.to_sym] = value.present? ? value.to_f : 50.0
    end
    
    { preference_vector: preference_vector }
  end
end

