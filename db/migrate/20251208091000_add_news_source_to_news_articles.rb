class AddNewsSourceToNewsArticles < ActiveRecord::Migration[8.1]
  def up
    # Add foreign key column first
    add_reference :news_articles, :news_source, foreign_key: true, index: true
    
    # Create news_sources from existing articles using Ruby
    # This will be done in a rake task instead for better error handling
    # Migration just adds the column structure
  end
  
  def down
    remove_reference :news_articles, :news_source, foreign_key: true
  end
end

