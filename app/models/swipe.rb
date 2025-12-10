class Swipe < ApplicationRecord
  belongs_to :user
  belongs_to :news_article
  
  after_save :update_user_preferences, if: :should_update_preferences?
  
  def right_swipe?
    reaction == 'right'
  end
  
  def left_swipe?
    reaction == 'left'
  end
  
  private
  
  def should_update_preferences?
    # Update preferences if this is a right swipe
    # Trigger on create (new record) or when reaction changes to 'right'
    return false unless right_swipe?
    
    # New record (just created)
    return true if saved_change_to_id?
    
    # Existing record changed to 'right'
    saved_change_to_reaction?(from: 'left', to: 'right') || saved_change_to_reaction?(from: nil, to: 'right')
  end
  
  def update_user_preferences
    pref = user.user_preference || user.create_user_preference
    pref.update_from_liked_article(news_article)
  end
end
