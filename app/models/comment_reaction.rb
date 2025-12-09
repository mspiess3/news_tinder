class CommentReaction < ApplicationRecord
  belongs_to :comment
  belongs_to :user

  validates :reaction, presence: true, inclusion: { in: %w[like dislike] }
  validates :user_id, uniqueness: { scope: :comment_id, message: "can only react once per comment" }

  scope :likes, -> { where(reaction: 'like') }
  scope :dislikes, -> { where(reaction: 'dislike') }
end

