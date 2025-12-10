class CommentsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_news_article
  before_action :set_comment, only: [ :destroy ]

  def create
    @comment = @news_article.comments.build(comment_params)
    @comment.user = current_user

    if @comment.save
      redirect_to swipe_articles_path(article_id: @news_article.id), notice: "Comment posted successfully."
    else
      redirect_to swipe_articles_path(article_id: @news_article.id), alert: "Error creating comment."
    end
  end

  def destroy
    if @comment.user == current_user
      @comment.destroy
      redirect_to swipe_articles_path(article_id: @news_article.id), notice: "Comment deleted."
    else
      redirect_to swipe_articles_path(article_id: @news_article.id), alert: "You can only delete your own comments."
    end
  end

  private

  def set_news_article
    @news_article = NewsArticle.find(params[:news_article_id])
  end

  def set_comment
    @comment = @news_article.comments.find(params[:id])
  end

  def comment_params
    params.require(:comment).permit(:body, :parent_id)
  end
end
