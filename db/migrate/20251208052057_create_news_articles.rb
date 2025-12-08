class CreateNewsArticles < ActiveRecord::Migration[8.1]
  def change
    create_table :news_articles do |t|
      t.string :article_name
      t.text :article_summary
      t.string :article_url
      t.text :article_vector

      t.timestamps
    end
  end
end
