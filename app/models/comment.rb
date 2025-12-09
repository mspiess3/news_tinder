class Comment < ApplicationRecord
  belongs_to :news_article
  belongs_to :user
  
  # Optional: for nested/reply comments
  belongs_to :parent, class_name: 'Comment', optional: true
  has_many :replies, class_name: 'Comment', foreign_key: 'parent_id', dependent: :destroy
  has_many :comment_reactions, dependent: :destroy
  has_many :likes, -> { where(reaction: 'like') }, class_name: 'CommentReaction'
  has_many :dislikes, -> { where(reaction: 'dislike') }, class_name: 'CommentReaction'

  validates :body, presence: true, length: { minimum: 1, maximum: 5000 }

  scope :top_level, -> { where(parent_id: nil) }
  scope :recent, -> { order(created_at: :desc) }

  def liked_by?(user)
    return false unless user
    comment_reactions.exists?(user: user, reaction: 'like')
  end

  def disliked_by?(user)
    return false unless user
    comment_reactions.exists?(user: user, reaction: 'dislike')
  end

  def likes_count
    likes.count
  end

  def dislikes_count
    dislikes.count
  end
end

