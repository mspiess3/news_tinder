class User < ApplicationRecord
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  has_one :user_preference, dependent: :destroy
  has_many :swipes, dependent: :destroy
  has_many :news_articles, through: :swipes

  after_create :create_default_preferences

  def create_default_preferences
    create_user_preference(
      preference_vector: {
        finance: 0.0,
        science: 0.0,
        politics: 0.0,
        culture: 0.0,
        sports: 0.0
      }
    )
  end
end
