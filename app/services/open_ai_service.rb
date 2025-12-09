require 'openai'
require 'faraday'

class OpenAiService
  def self.score_article_categories(title, description)
    api_key = ENV['open_ai_key']
    
    if api_key.blank?
      raise "OpenAI key not found. Please set open_ai_key in your .env file"
    end

    # Configure Faraday to disable SSL verification globally (development only)
    Faraday.default_connection_options.ssl.verify = false
    
    # Configure client
    client = OpenAI::Client.new(
      access_token: api_key,
      request_timeout: 240
    )
    
    # Build the prompt asking for category scores
    categories_list = NewsArticle::CATEGORIES.join(', ')
    
    prompt = <<~PROMPT
      Analyze this news article and provide relevance scores (0-100) for each category.
      
      Title: #{title}
      Description: #{description}
      
      Categories to score: #{categories_list}
      
      For each category, provide a score from 0-100 where:
      - 0 = Not relevant at all
      - 50 = Somewhat relevant
      - 100 = Highly relevant
      
      Return ONLY a valid JSON object with category names as keys and scores (0-100) as values.
      Example format: {"finance": 85, "world_news": 92, "science": 15, ...}
      
      Include ALL categories in your response, even if the score is 0.
    PROMPT

    # Use model from environment variable or default to gpt-4o-mini
    model = ENV['OPENAI_MODEL'] || "gpt-4o-mini"
    
    begin
      response = client.chat(
        parameters: {
          model: model,
          messages: [
            { role: "system", content: "You are a news categorization expert. Always return valid JSON only." },
            { role: "user", content: prompt }
          ],
          temperature: 0.3,
          response_format: { type: "json_object" }
        }
      )
    rescue Faraday::Error => e
      # Extract error details from Faraday response
      error_body = begin
        JSON.parse(e.response[:body]) if e.response && e.response[:body]
      rescue
        e.response[:body] if e.response
      end
      error_message = error_body.is_a?(Hash) ? error_body['error']&.dig('message') || error_body.to_s : error_body || e.message
      raise "OpenAI API Error: #{error_message}"
    end

    if response.dig('choices', 0, 'message', 'content')
      json_content = response.dig('choices', 0, 'message', 'content')
      JSON.parse(json_content)
    elsif response['error']
      raise "OpenAI API Error: #{response['error']['message'] || response['error']}"
    else
      raise "OpenAI API Error: Unexpected response format - #{response}"
    end
  rescue JSON::ParserError => e
    raise "Failed to parse OpenAI response as JSON: #{e.message}"
  rescue => e
    raise "OpenAI API Error: #{e.message}"
  end
end

