# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2025_12_10_181346) do
  create_table "active_storage_attachments", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.bigint "record_id", null: false
    t.string "record_type", null: false
    t.index ["blob_id"], name: "index_active_storage_attachments_on_blob_id"
    t.index ["record_type", "record_id", "name", "blob_id"], name: "index_active_storage_attachments_uniqueness", unique: true
  end

  create_table "active_storage_blobs", force: :cascade do |t|
    t.bigint "byte_size", null: false
    t.string "checksum"
    t.string "content_type"
    t.datetime "created_at", null: false
    t.string "filename", null: false
    t.string "key", null: false
    t.text "metadata"
    t.string "service_name", null: false
    t.index ["key"], name: "index_active_storage_blobs_on_key", unique: true
  end

  create_table "active_storage_variant_records", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.string "variation_digest", null: false
    t.index ["blob_id", "variation_digest"], name: "index_active_storage_variant_records_uniqueness", unique: true
  end

  create_table "comment_reactions", force: :cascade do |t|
    t.integer "comment_id", null: false
    t.datetime "created_at", null: false
    t.string "reaction", null: false
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.index ["comment_id", "reaction"], name: "index_comment_reactions_on_comment_id_and_reaction"
    t.index ["comment_id", "user_id"], name: "index_comment_reactions_on_comment_id_and_user_id", unique: true
    t.index ["comment_id"], name: "index_comment_reactions_on_comment_id"
    t.index ["user_id"], name: "index_comment_reactions_on_user_id"
  end

  create_table "comments", force: :cascade do |t|
    t.text "body", null: false
    t.datetime "created_at", null: false
    t.integer "news_article_id", null: false
    t.integer "parent_id"
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.index ["news_article_id", "created_at"], name: "index_comments_on_news_article_id_and_created_at"
    t.index ["news_article_id"], name: "index_comments_on_news_article_id"
    t.index ["parent_id"], name: "index_comments_on_parent_id"
    t.index ["user_id", "created_at"], name: "index_comments_on_user_id_and_created_at"
    t.index ["user_id"], name: "index_comments_on_user_id"
  end

  create_table "news_articles", force: :cascade do |t|
    t.string "article_name"
    t.text "article_summary"
    t.string "article_url"
    t.text "article_vector"
    t.string "author"
    t.text "content"
    t.datetime "created_at", null: false
    t.integer "news_source_id"
    t.text "openai_category_scores"
    t.datetime "published_at"
    t.string "source_id"
    t.string "source_name"
    t.datetime "updated_at", null: false
    t.string "url_to_image"
    t.index ["article_url"], name: "index_news_articles_on_article_url", unique: true
    t.index ["news_source_id"], name: "index_news_articles_on_news_source_id"
    t.index ["published_at"], name: "index_news_articles_on_published_at"
    t.index ["source_id"], name: "index_news_articles_on_source_id"
  end

  create_table "news_sources", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.integer "credibility_score", default: 50, null: false
    t.string "name", null: false
    t.string "source_id", null: false
    t.datetime "updated_at", null: false
    t.index ["credibility_score"], name: "index_news_sources_on_credibility_score"
    t.index ["source_id"], name: "index_news_sources_on_source_id", unique: true
  end

  create_table "swipes", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.integer "news_article_id", null: false
    t.string "reaction"
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.index ["news_article_id"], name: "index_swipes_on_news_article_id"
    t.index ["user_id"], name: "index_swipes_on_user_id"
  end

  create_table "user_preferences", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.text "preference_vector"
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.index ["user_id"], name: "index_user_preferences_on_user_id"
  end

  create_table "users", force: :cascade do |t|
    t.text "bio"
    t.datetime "created_at", null: false
    t.datetime "current_sign_in_at"
    t.string "current_sign_in_ip"
    t.string "email"
    t.string "encrypted_password", default: "", null: false
    t.string "first_name"
    t.string "last_name"
    t.datetime "last_sign_in_at"
    t.string "last_sign_in_ip"
    t.string "linkedin_url"
    t.datetime "remember_created_at"
    t.datetime "reset_password_sent_at"
    t.string "reset_password_token"
    t.integer "sign_in_count", default: 0, null: false
    t.datetime "updated_at", null: false
    t.string "username"
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "comment_reactions", "comments"
  add_foreign_key "comment_reactions", "users"
  add_foreign_key "comments", "comments", column: "parent_id"
  add_foreign_key "comments", "news_articles"
  add_foreign_key "comments", "users"
  add_foreign_key "news_articles", "news_sources"
  add_foreign_key "swipes", "news_articles"
  add_foreign_key "swipes", "users"
  add_foreign_key "user_preferences", "users"
end
