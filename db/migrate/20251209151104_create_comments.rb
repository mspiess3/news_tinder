class CreateComments < ActiveRecord::Migration[8.1]
  def change
    create_table :comments do |t|
      t.references :news_article, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.text :body, null: false
      t.references :parent, null: true, foreign_key: { to_table: :comments }

      t.timestamps
    end

    add_index :comments, [ :news_article_id, :created_at ]
    add_index :comments, [ :user_id, :created_at ]
  end
end
