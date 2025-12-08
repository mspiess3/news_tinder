class AddNewsApiAndOpenaiFieldsToNewsArticles < ActiveRecord::Migration[8.1]
  def change
    # NewsAPI fields
    add_column :news_articles, :author, :string
    add_column :news_articles, :source_id, :string
    add_column :news_articles, :source_name, :string
    add_column :news_articles, :url_to_image, :string
    add_column :news_articles, :published_at, :datetime
    add_column :news_articles, :content, :text
    
    add_column :news_articles, :openai_category_scores, :text
    
    # Indexes for common queries
    add_index :news_articles, :published_at
    add_index :news_articles, :source_id
    add_index :news_articles, :article_url, unique: true  # Prevent duplicates
  end
end

