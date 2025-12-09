class CreateNewsSources < ActiveRecord::Migration[8.1]
  def change
    create_table :news_sources do |t|
      t.string :source_id, null: false  # NewsAPI source ID (e.g., "bbc-news")
      t.string :name, null: false       # Display name (e.g., "BBC News")
      t.integer :credibility_score, default: 50, null: false  # 0-100
      t.timestamps
    end
    
    add_index :news_sources, :source_id, unique: true
    add_index :news_sources, :credibility_score
  end
end

