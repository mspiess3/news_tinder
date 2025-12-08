class UserPreference < ApplicationRecord
  belongs_to :user
  serialize :preference_vector, coder: JSON
  
  # Update preferences based on a liked article (swiped right)
  def update_from_liked_article(article)
    return unless article.openai_category_scores.present?
    
    # Count only "right" swipes (likes) - includes the current swipe
    liked_count = user.swipes.where(reaction: 'right').count
    weight_new = 1.0 / (liked_count + 1)
    weight_old = liked_count.to_f / (liked_count + 1)
    
    new_vector = preference_vector.dup
    # Handle both string and symbol keys from JSON
    article.openai_category_scores.each do |category, score|
      category_sym = category.to_sym
      current_score = new_vector[category_sym] || 50.0
      new_vector[category_sym] = (current_score * weight_old) + (score.to_f * weight_new)
    end
    
    update(preference_vector: new_vector)
  end
end
