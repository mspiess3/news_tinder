class CreateCommentReactions < ActiveRecord::Migration[8.1]
  def change
    create_table :comment_reactions do |t|
      t.references :comment, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.string :reaction, null: false

      t.timestamps
    end

    add_index :comment_reactions, [ :comment_id, :user_id ], unique: true
    add_index :comment_reactions, [ :comment_id, :reaction ]
  end
end
