class NewsSource < ApplicationRecord
  has_many :news_articles, dependent: :nullify
  
  validates :source_id, presence: true, uniqueness: true
  validates :name, presence: true
  validates :credibility_score, inclusion: { in: 0..100 }
end

