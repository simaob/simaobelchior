class ArticlesController < ApplicationController
  include CountsPageViews

  READING_LIST_TAG = Tag::READING_LIST

  before_action :set_sidebar, only: %i[index show]
  after_action :count_feed_fetch, only: :feed

  def index
    @articles = Article.published.with_rich_text_body_and_embeds.includes(:tags)
    @query = params[:q].to_s.squish.first(100).presence

    # Search all articles, or filter by tag if specified
    if @query
      @articles = @articles.search(@query)
    elsif params[:tag].present?
      @tag = Tag.find_by(name: params[:tag].downcase)
      @articles = @articles.joins(:tags).where(tags: { id: @tag.id }) if @tag
    end

    # Paginate (10 articles per page, as the index shows them in full)
    @articles = @articles.page(params[:page]).per(10)

    @topic_tags = Tag.joins(:articles)
                     .where(articles: { published_at: ..Time.current })
                     .group(:id)
                     .order(Arel.sql("COUNT(articles.id) DESC"), :name)
                     .limit(8)
  end

  def show
    @article = Article.published.find_by!(slug: params[:slug])
    @older = @article.older
    @newer = @article.newer
    # No point pointing readers to the article they are already on
    @featured = nil if @featured == @article
  end

  def feed
    @articles = Article.published.includes(:tags).limit(20)
    respond_to do |format|
      format.rss { render layout: false }
    end
  end

  private

  # Feed readers fetching the feed, to estimate subscribers. See FeedFetch.
  def count_feed_fetch
    FeedFetch.record(ip: request.remote_ip, user_agent: request.user_agent) unless logged_in?
  rescue ActiveRecord::ActiveRecordError => error
    # A missed count shouldn't break the feed
    Rails.logger.warn("Feed fetch not counted: #{error.message}")
  end

  def set_sidebar
    @featured = Article.published.featured.first
    @latest_reading_list = Article.published.joins(:tags).find_by(tags: { name: READING_LIST_TAG })
    @blogroll = Link.exists?
    @year_in_review = Date.current <= YearInReview::ON_THE_BLOG_UNTIL
  end
end
