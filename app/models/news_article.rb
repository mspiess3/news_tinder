class NewsArticle < ApplicationRecord
  belongs_to :news_source, optional: true
  has_many :comments, dependent: :destroy
  has_many :swipes, dependent: :destroy
  serialize :openai_category_scores, coder: JSON
  
  # Categories for OpenAI scoring (scores 0-100)
  CATEGORIES = %w[
    finance world_news science politics culture sports technology health
    entertainment business environment education travel food fashion
    real_estate energy automotive space crime weather opinion military
    social_media ai_tech cryptocurrency startups economy international_relations
    climate medicine law media gaming music art literature religion
    human_rights immigration labor agriculture retail manufacturing
  ].freeze
  
  def source_credibility
    news_source&.credibility_score || 50
  end
end
