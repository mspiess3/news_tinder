class ArticlesController < ApplicationController
  before_action :authenticate_user!
  
  def swipe
    # Get user preferences
    user_prefs = current_user.user_preference&.preference_vector || {}
    
    # Get articles user hasn't swiped on yet
    swiped_article_ids = current_user.swipes.pluck(:news_article_id)
    available_articles = NewsArticle.where.not(id: swiped_article_ids)
                                   .where.not(openai_category_scores: nil)
                                   .where.not(openai_category_scores: '')
    
    if available_articles.empty?
      redirect_to root_path, notice: "You've swiped on all available articles!"
      return
    end
    
    # Calculate match score for each article and find the best match
    articles_array = available_articles.to_a
    @article = articles_array.max_by do |article|
      calculate_match_score(article, user_prefs)
    end
    
    # Fallback to random if no preferences set or no match found (shouldn't happen, but safety check)
    @article ||= articles_array.sample
    
    # Calculate preference match percentage for display
    @preference_match_percentage = @article ? calculate_preference_match(@article, user_prefs) : 0
  end
  
  def read
    @article = NewsArticle.find(params[:id])
    @return_to_swipe = params[:return_to] == 'swipe'
  end
  
  def liked
    # Get all articles the user has liked (swiped right)
    liked_swipes = current_user.swipes.where(reaction: 'right')
                              .includes(:news_article)
                              .order(created_at: :desc)
  
    @liked_articles = liked_swipes.map do |swipe|
      article = swipe.news_article
      next nil unless article # Skip if article was deleted
      
      # Calculate preference match percentage for this article
      user_prefs = current_user.user_preference&.preference_vector || {}
      preference_match = calculate_preference_match(article, user_prefs)
      
      {
        article: article,
        preference_match: preference_match,
        source_credibility: article.source_credibility,
        liked_at: swipe.created_at
      }
    end.compact
  end
  
  private
  
  # Extract preference match calculation to a helper method
  def calculate_preference_match(article, user_prefs)
    return 0 unless article.openai_category_scores.present?
    
    preference_score = 0.0
    article.openai_category_scores.each do |category, article_score|
      category_sym = category.to_sym
      user_pref = user_prefs[category_sym] || 50.0
      preference_score += (user_pref.to_f * article_score.to_f) / 100.0
    end
    
    max_possible_score = NewsArticle::CATEGORIES.length * 100.0
    ((preference_score / max_possible_score) * 100.0).round
  end
  
  def calculate_match_score(article, user_prefs)
    return 0 unless article.openai_category_scores.present?
    
    # Calculate preference match score
    preference_score = 0.0
    article.openai_category_scores.each do |category, article_score|
      # Handle both string and symbol keys
      category_sym = category.to_sym
      user_pref = user_prefs[category_sym] || 50.0 # Default to 50 if not set
      
      # Calculate weighted match: user preference * article score
      # Both are 0-100, so product is 0-10000
      # We normalize by dividing by 100 to get 0-100 range per category
      preference_score += (user_pref.to_f * article_score.to_f) / 100.0
    end
    
    # Normalize preference score to 0-100 range
    # Max possible score: if user_pref=100 and article_score=100 for all categories
    # With ~40 categories: max = 40 * 100 = 4000
    max_possible_score = NewsArticle::CATEGORIES.length * 100.0
    normalized_preference_score = (preference_score / max_possible_score) * 100.0
    
    # Get source credibility (uses news_source relationship)
    source_credibility = article.source_credibility
    
    # Combined score: 90% preference match + 10% source credibility
    final_score = (0.9 * normalized_preference_score) + (0.1 * source_credibility)
    
    final_score
  end
end

