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
    
    # Start with existing preference_vector to preserve values that aren't being updated
    # Handle nil case safely - if preference_vector is nil, start with empty hash
    existing_vector = (@user_preference.preference_vector&.dup) || {}
    
    # Only update categories that were actually submitted in the form
    preference_vector = NewsArticle::CATEGORIES.each_with_object(existing_vector) do |category, hash|
      value = permitted[category.to_sym]
      
      # If value was submitted, use it; otherwise preserve existing value
      if value.present?
        hash[category.to_sym] = value.to_f
      else
        # Preserve existing value, handling both symbol and string keys from JSON
        hash[category.to_sym] ||= hash[category.to_s] || 50.0
      end
    end
    
    { preference_vector: preference_vector }
  end
end

