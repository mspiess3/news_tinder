namespace :articles do
  desc "Fetch and process articles from NewsAPI (Everything endpoint - tries different search queries)"
  task fetch: :environment do
    # List of search queries to try (rotates through these to get different articles)
    search_queries = [
      'news',
      'politics',
      'technology',
      'sports',
      'business',
      'entertainment',
      'science',
      'health',
      'world',
      'economy'
    ]
    
    puts "Fetching articles from NewsAPI (Everything endpoint)..."
    puts "Will try different search queries to find new articles.\n"
    
    begin
      total_new = 0
      total_skipped = 0
      total_errors = 0
      queries_tried = 0
      
      search_queries.each do |query|
        queries_tried += 1
        puts "\n=== Trying search query: '#{query}' ==="
        
        begin
          articles = NewsApiService.fetch_everything(query: query, page_size: 100, language: 'en', sort_by: 'publishedAt', page: 1)
          
          if articles.empty?
            puts "No articles found for '#{query}'. Trying next query..."
            next
          end
          
          puts "Found #{articles.count} articles. Processing one at a time..."
          
          processed = 0
          new_articles = 0
          skipped = 0
          errors = 0
          
          articles.each_with_index do |article_data, index|
            result = ArticleProcessor.process(article_data)
            
            if result[:success]
              processed += 1
              if result[:skipped]
                skipped += 1
                status = "SKIPPED (already exists)"
              elsif result[:was_new]
                new_articles += 1
                status = "NEW"
              else
                status = "EXISTING"
              end
              title = article_data['title'] || 'No title'
              puts "[#{index + 1}/#{articles.count}] #{status}: #{title[0..60]}..."
            else
              errors += 1
              puts "[#{index + 1}/#{articles.count}] ERROR: #{result[:errors].join(', ')}"
            end
          end
          
          total_new += new_articles
          total_skipped += skipped
          total_errors += errors
          
          puts "\n=== Query '#{query}' Summary ==="
          puts "Total processed: #{processed}"
          puts "New articles: #{new_articles}"
          puts "Skipped (already exist): #{skipped}"
          puts "Errors: #{errors}"
          
          # If we found new articles, we can stop (or continue to get more variety)
          # For now, let's continue through all queries to maximize article collection
          
        rescue => e
          if e.message.include?('too many results') || e.message.include?('max of 100 results')
            puts "⚠️  Reached NewsAPI free tier limit (100 results max) for query '#{query}'."
            puts "Skipping remaining queries to avoid hitting daily limit."
            break
          else
            puts "ERROR for query '#{query}': #{e.message}"
            total_errors += 1
          end
        end
      end
      
      puts "\n=== Overall Summary ==="
      puts "Queries tried: #{queries_tried}"
      puts "Total new articles: #{total_new}"
      puts "Total skipped: #{total_skipped}"
      puts "Total errors: #{total_errors}"
      
    rescue => e
      puts "ERROR: #{e.message}"
      puts e.backtrace.first(5)
    end
  end

  desc "Review articles with OpenAI and assign category scores"
  task review: :environment do
    # Find articles that haven't been reviewed yet
    # Check for nil, empty string, or empty hash after deserialization
    all_articles = NewsArticle.all
    unreviewed_articles = all_articles.select do |article|
      scores = article.openai_category_scores
      scores.nil? || (scores.is_a?(Hash) && scores.empty?) || (scores.is_a?(String) && scores.strip.empty?)
    end
    
    if unreviewed_articles.empty?
      puts "No unreviewed articles found. All articles have been scored!"
      next
    end
    
    puts "Found #{unreviewed_articles.count} unreviewed articles."
    puts "Reviewing articles one at a time with OpenAI...\n"
    
    reviewed = 0
    errors = 0
    total_count = unreviewed_articles.count
    
    unreviewed_articles.each_with_index do |article, index|
      title_preview = (article.article_name || 'No title')[0..60]
      puts "\n[#{index + 1}/#{total_count}] Reviewing: #{title_preview}..."
      
      begin
        # Get category scores from OpenAI
        scores = OpenAiService.score_article_categories(
          article.article_name || '',
          article.article_summary || ''
        )
        
        # Convert string keys to symbols and ensure all categories are present
        category_scores = {}
        NewsArticle::CATEGORIES.each do |category|
          score = scores[category] || scores[category.to_sym] || 0
          category_scores[category.to_sym] = score.to_i.clamp(0, 100)
        end
        
        # Update article with scores
        article.update(openai_category_scores: category_scores)
        
        reviewed += 1
        top_categories = category_scores.sort_by { |k, v| -v }.first(3).map { |k, v| "#{k}(#{v})" }.join(', ')
        percentage = (reviewed.to_f / total_count * 100).round(1)
        puts "✓ Scored successfully. Top categories: #{top_categories}"
        puts "  Progress: #{reviewed}/#{total_count} Reviewed, #{percentage}% done..."
        
        # Small delay to avoid rate limiting (optional, but recommended)
        sleep(0.5) if index < total_count - 1
        
      rescue => e
        errors += 1
        processed = reviewed + errors
        percentage = (processed.to_f / total_count * 100).round(1)
        puts "✗ ERROR: #{e.message}"
        puts "  Progress: #{reviewed}/#{total_count} Reviewed (#{processed} processed), #{percentage}% done..."
        # Show more details for debugging
        if ENV['DEBUG']
          puts "   Full error: #{e.class}: #{e.message}"
          puts e.backtrace.first(3)
        end
      end
    end
    
    puts "\n=== Review Summary ==="
    puts "Articles reviewed: #{reviewed}"
    puts "Errors: #{errors}"
  end
end

