namespace :sources do
  desc "Extract unique sources from articles and create NewsSource records"
  task extract: :environment do
    puts "Extracting unique sources from articles..."
    
    # Get all unique source combinations
    sources_data = NewsArticle.where.not(source_id: nil)
                              .or(NewsArticle.where.not(source_name: nil))
                              .pluck(:source_id, :source_name)
                              .uniq
    
    if sources_data.empty?
      puts "No sources found in articles."
      next
    end
    
    created = 0
    skipped = 0
    
    sources_data.each do |source_id, source_name|
      next if source_id.blank? && source_name.blank?
      
      # Use source_id as unique identifier, fallback to parameterized name
      identifier = source_id.presence || "name-#{source_name.parameterize}"
      name = source_name.presence || source_id || "Unknown Source"
      
      source = NewsSource.find_or_create_by(source_id: identifier) do |s|
        s.name = name
        s.credibility_score = 50  # Default until scored
      end
      
      if source.persisted? && source.previously_new_record?
        created += 1
        puts "Created source: #{source.name} (#{source.source_id})"
      else
        skipped += 1
      end
    end
    
    # Now link articles to sources
    puts "\nLinking articles to sources..."
    linked = 0
    
    NewsArticle.where(news_source_id: nil).find_each do |article|
      next if article.source_id.blank? && article.source_name.blank?
      
      identifier = article.source_id.presence || "name-#{article.source_name.parameterize}"
      source = NewsSource.find_by(source_id: identifier)
      
      if source
        article.update(news_source_id: source.id)
        linked += 1
      end
    end
    
    puts "\n=== Summary ==="
    puts "Sources created: #{created}"
    puts "Sources skipped (already exist): #{skipped}"
    puts "Articles linked: #{linked}"
    puts "Total sources: #{NewsSource.count}"
  end
  
  desc "Score all sources using OpenAI"
  task score: :environment do
    unscored_sources = NewsSource.where(credibility_score: 50)  # Default score
    all_sources = NewsSource.all
    
    puts "Found #{unscored_sources.count} sources with default score."
    puts "Total sources: #{all_sources.count}"
    puts "\nScore all sources? (y/n) - This will cost ~$0.01-0.05 per source"
    answer = STDIN.gets.chomp.downcase
    
    sources_to_score = answer == 'y' ? all_sources : unscored_sources
    total = sources_to_score.count
    
    if total == 0
      puts "No sources to score."
      next
    end
    
    puts "\nScoring #{total} sources with OpenAI...\n"
    
    scored = 0
    errors = 0
    
    sources_to_score.each_with_index do |source, index|
      puts "[#{index + 1}/#{total}] Scoring: #{source.name} (#{source.source_id})..."
      
      begin
        score = SourceCredibilityService.score_source(source.name, source.source_id)
        source.update(credibility_score: score)
        scored += 1
        puts "  ✓ Scored: #{score}/100"
        
        sleep(0.5) if index < total - 1
      rescue => e
        errors += 1
        puts "  ✗ ERROR: #{e.message}"
        if ENV['DEBUG']
          puts "   Full error: #{e.class}: #{e.message}"
          puts e.backtrace.first(3)
        end
      end
    end
    
    puts "\n=== Summary ==="
    puts "Sources scored: #{scored}"
    puts "Errors: #{errors}"
  end
end

