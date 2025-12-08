class CreateSwipes < ActiveRecord::Migration[8.1]
  def change
    create_table :swipes do |t|
      t.references :user, null: false, foreign_key: true
      t.references :news_article, null: false, foreign_key: true
      t.string :reaction

      t.timestamps
    end
  end
end
