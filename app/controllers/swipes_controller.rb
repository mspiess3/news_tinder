class SwipesController < ApplicationController
  before_action :authenticate_user!
  
  def create
    @article = NewsArticle.find(params[:article_id])
    reaction = params[:reaction] # 'right' or 'left'
    
    # Check if swipe already exists
    existing_swipe = current_user.swipes.find_by(news_article: @article)
    
    if existing_swipe
      # Update existing swipe
      if existing_swipe.update(reaction: reaction)
        swipe = existing_swipe
      else
        redirect_to swipe_articles_path, alert: 'Error updating swipe'
        return
      end
    else
      # Create new swipe record
      swipe = current_user.swipes.create(
        news_article: @article,
        reaction: reaction
      )
    end
    
    if swipe.persisted?
      # Redirect to next article
      redirect_to swipe_articles_path, notice: reaction == 'right' ? 'Liked!' : 'Passed'
    else
      redirect_to swipe_articles_path, alert: 'Error processing swipe'
    end
  end
end

