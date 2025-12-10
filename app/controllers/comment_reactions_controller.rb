class CommentReactionsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_comment

  def create
    reaction_type = params[:reaction] # 'like' or 'dislike'
    article_id = @comment.news_article_id
    
    unless %w[like dislike].include?(reaction_type)
      redirect_to swipe_articles_path(article_id: article_id), alert: 'Invalid reaction'
      return
    end

    # Check if user already reacted
    existing_reaction = @comment.comment_reactions.find_by(user: current_user)

    if existing_reaction
      if existing_reaction.reaction == reaction_type
        # Same reaction - remove it (toggle off)
        existing_reaction.destroy
        redirect_to swipe_articles_path(article_id: article_id), notice: 'Reaction removed'
      else
        # Different reaction - update it
        existing_reaction.update(reaction: reaction_type)
        redirect_to swipe_articles_path(article_id: article_id), notice: 'Reaction updated'
      end
    else
      # New reaction
      @comment.comment_reactions.create(user: current_user, reaction: reaction_type)
      redirect_to swipe_articles_path(article_id: article_id), notice: reaction_type == 'like' ? 'Liked!' : 'Disliked'
    end
  end

  private

  def set_comment
    @comment = Comment.find(params[:comment_id])
  end
end

