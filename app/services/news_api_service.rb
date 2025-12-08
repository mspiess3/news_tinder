class NewsApiService
  include HTTParty
  base_uri 'https://newsapi.org/v2'
  
  # Disable SSL verification for development (not recommended for production)
  default_options.update(verify: false)

  def self.fetch_top_headlines(country: 'us', page_size: 100)
    api_key = ENV['news_api_key']
    
    if api_key.blank?
      raise "NewsAPI key not found. Please set news_api_key in your .env file"
    end

    response = get('/top-headlines', {
      query: {
        country: country,
        pageSize: page_size,
        apiKey: api_key
      }
    })

    if response.success? && response['status'] == 'ok'
      response['articles'] || []
    else
      error_message = response['message'] || 'Unknown error'
      raise "NewsAPI Error: #{error_message}"
    end
  end

  def self.fetch_everything(query: 'news', page_size: 100, language: 'en', sort_by: 'publishedAt', page: 1)
    api_key = ENV['news_api_key']
    
    if api_key.blank?
      raise "NewsAPI key not found. Please set news_api_key in your .env file"
    end

    response = get('/everything', {
      query: {
        q: query,
        pageSize: page_size,
        language: language,
        sortBy: sort_by,
        page: page,
        apiKey: api_key
      }
    })

    if response.success? && response['status'] == 'ok'
      response['articles'] || []
    else
      error_message = response['message'] || 'Unknown error'
      raise "NewsAPI Error: #{error_message}"
    end
  end
end

