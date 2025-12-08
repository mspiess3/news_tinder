class Swipe < ApplicationRecord
  belongs_to :user
  belongs_to :news_article
  
  after_create :update_user_preferences, if: :right_swipe?
  
  def right_swipe?
    reaction == 'right'
  end
  
  def left_swipe?
    reaction == 'left'
  end
  
  private
  
  def update_user_preferences
    user.user_preference.update_from_liked_article(news_article)
  end
end
