class ArticlesController < ApplicationController
  before_action :authenticate_user!
  
  def swipe
    # Get user preferences
    user_prefs = current_user.user_preference&.preference_vector || {}
    
    # Initialize default value
    @from_specific_article = false
    
    # Check if a specific article was requested (from public feed)
    if params[:article_id].present?
      @article = NewsArticle.find_by(id: params[:article_id])
      if @article.nil? || (@article.openai_category_scores.blank? || @article.openai_category_scores == '')
        redirect_to swipe_articles_path, alert: 'Article not found or not available.'
        return
      end
      # Store that we're viewing a specific article (not the algorithm feed)
      @from_specific_article = true
    else
      # Default behavior: use algorithm to find best match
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
    end
    
    # Calculate preference match percentage for display
    @preference_match_percentage = @article ? calculate_preference_match(@article, user_prefs) : 0
    
    # Load comments for the current article (including replies)
    if @article
      @comments = @article.comments.top_level.includes(:user, :replies, comment_reactions: :user, replies: [:user, :comment_reactions]).recent
      @comment = @article.comments.build
    end
  end
  
  def read
    @article = NewsArticle.find(params[:id])
    @return_to_swipe = params[:return_to] == 'swipe'
    @comments = @article.comments.top_level.includes(:user).recent
    @comment = @article.comments.build
  end
  
  def liked
    # Get all articles the user has liked (swiped right)
    liked_swipes = current_user.swipes.where(reaction: 'right')
                              .includes(:news_article)
                              .order(created_at: :desc)
  
    all_liked_articles = liked_swipes.map do |swipe|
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
    
    # Get available categories from ALL liked articles (before filtering)
    @available_categories = {}
    all_liked_articles.each do |item|
      article = item[:article]
      next unless article.openai_category_scores.present?
      
      article.openai_category_scores.each do |category, score|
        if score.to_f > 0
          @available_categories[category] ||= 0
          @available_categories[category] += 1
        end
      end
    end
    @available_categories = @available_categories.sort_by { |k, v| -v }.to_h
    
    # Filter by multiple categories if provided
    if params[:categories].present? && params[:categories].is_a?(Array)
      @selected_categories = params[:categories].select { |c| NewsArticle::CATEGORIES.include?(c) }
      if @selected_categories.any?
        @liked_articles = all_liked_articles.select do |item|
          article = item[:article]
          next false unless article.openai_category_scores.present?
          
          # Check if article matches ALL of the selected categories (AND logic)
          @selected_categories.all? do |category|
            category_score = article.openai_category_scores[category] || 
                           article.openai_category_scores[category.to_sym]
            category_score.to_f > 0
          end
        end
      else
        @selected_categories = []
        @liked_articles = all_liked_articles
      end
    else
      @selected_categories = []
      @liked_articles = all_liked_articles
    end
  end

  def public
    # Top liked articles (by swipe count where reaction = 'right')
    @top_liked = NewsArticle.joins(:swipes)
                            .where(swipes: { reaction: 'right' })
                            .group('news_articles.id')
                            .order('COUNT(swipes.id) DESC')
                            .limit(10)
                            .includes(:news_source, :swipes, :comments)
    
    # Top commented articles (by comment count)
    @top_commented = NewsArticle.joins(:comments)
                                .group('news_articles.id')
                                .order('COUNT(comments.id) DESC')
                                .limit(10)
                                .includes(:news_source, :swipes, :comments)
    
    # Calculate stats for each article
    @top_liked_with_stats = @top_liked.map do |article|
      {
        article: article,
        likes_count: article.swipes.select { |s| s.reaction == 'right' }.count,
        comments_count: article.comments.count,
        source_credibility: article.source_credibility
      }
    end
    
    @top_commented_with_stats = @top_commented.map do |article|
      {
        article: article,
        likes_count: article.swipes.select { |s| s.reaction == 'right' }.count,
        comments_count: article.comments.count,
        source_credibility: article.source_credibility
      }
    end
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

