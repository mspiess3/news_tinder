class User < ApplicationRecord
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  has_one :user_preference, dependent: :destroy
  has_many :swipes, dependent: :destroy
  has_many :news_articles, through: :swipes
  has_many :comments, dependent: :destroy
  has_many :comment_reactions, dependent: :destroy

  after_create :create_default_preferences

  def create_default_preferences
    # Initialize all categories at 50.0
    initial_vector = NewsArticle::CATEGORIES.each_with_object({}) do |category, hash|
      hash[category.to_sym] = 50.0
    end
    
    create_user_preference(preference_vector: initial_vector)
  end
  
  def top_3_preferences
    preference_vector = user_preference&.preference_vector || {}
    # Convert to array of [category, score] and sort by score (descending)
    sorted_prefs = preference_vector.map do |category, score|
      [category.to_s, score.to_f]
    end.sort_by { |_, score| -score }
    
    # Return top 3
    sorted_prefs.first(3)
  end
end
