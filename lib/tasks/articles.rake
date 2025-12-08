namespace :articles do
  desc "Fetch and process articles from NewsAPI (Everything endpoint - up to 100 articles)"
  task fetch: :environment do
    page = (ENV['PAGE'] || 1).to_i
    max_pages = 5  # Try up to 5 pages
    
    puts "Fetching articles from NewsAPI (Everything endpoint, starting at page #{page})..."
    
    begin
      new_articles_found = false
      current_page = page
      total_new = 0
      total_skipped = 0
      total_errors = 0
      
      while current_page <= max_pages && !new_articles_found
        articles = NewsApiService.fetch_everything(query: 'news', page_size: 100, language: 'en', sort_by: 'publishedAt', page: current_page)
        
        if articles.empty?
          puts "No more articles found on page #{current_page}."
          break
        end
        
        puts "\n--- Page #{current_page} ---"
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
              new_articles_found = true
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
        
        puts "\n=== Page #{current_page} Summary ==="
        puts "Total processed: #{processed}"
        puts "New articles: #{new_articles}"
        puts "Skipped (already exist): #{skipped}"
        puts "Errors: #{errors}"
        
        # If all articles were skipped, try next page
        if new_articles == 0 && skipped > 0
          puts "\nAll articles on page #{current_page} already exist. Trying next page..."
          current_page += 1
        else
          break
        end
      end
      
      puts "\n=== Overall Summary ==="
      puts "Pages processed: #{current_page - page}"
      puts "Total new articles: #{total_new}"
      puts "Total skipped: #{total_skipped}"
      puts "Total errors: #{total_errors}"
      
    rescue => e
      puts "ERROR: #{e.message}"
      puts e.backtrace.first(5)
    end
  end
end

