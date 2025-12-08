class ArticleProcessor
  def self.process(article_data)
    # Skip articles without URLs (can't uniquely identify them)
    return { success: false, errors: ['Article URL is missing'] } if article_data['url'].blank?
    
    # Check if article already exists - skip if it does
    existing_article = NewsArticle.find_by(article_url: article_data['url'])
    if existing_article
      return { success: true, article: existing_article, was_new: false, skipped: true }
    end
    
    # Create new article
    article = NewsArticle.new(article_url: article_data['url'])
    
    article.article_name = article_data['title']
    article.article_summary = article_data['description']
    article.author = article_data['author']
    article.source_id = article_data.dig('source', 'id')
    article.source_name = article_data.dig('source', 'name')
    article.url_to_image = article_data['urlToImage']
    article.content = article_data['content']
    
    # Parse published_at date safely
    if article_data['publishedAt'].present?
      begin
        article.published_at = Time.parse(article_data['publishedAt'])
      rescue ArgumentError => e
        # Log error but don't fail - just skip the date
        Rails.logger.warn("Failed to parse date: #{article_data['publishedAt']} - #{e.message}")
      end
    end
    
    if article.save
      { success: true, article: article, was_new: true, skipped: false }
    else
      { success: false, errors: article.errors.full_messages }
    end
  end
end

