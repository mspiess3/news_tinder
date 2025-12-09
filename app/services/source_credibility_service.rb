require 'openai'
require 'faraday'

class SourceCredibilityService
  def self.score_source(source_name, source_id = nil)
    api_key = ENV['open_ai_key']
    
    if api_key.blank?
      raise "OpenAI key not found. Please set open_ai_key in your .env file"
    end

    Faraday.default_connection_options.ssl.verify = false
    
    client = OpenAI::Client.new(
      access_token: api_key,
      request_timeout: 240
    )
    
    prompt = <<~PROMPT
      Rate the credibility and journalistic quality of this news source on a scale of 0-100.
      
      Source Name: #{source_name}
      #{source_id ? "Source ID: #{source_id}" : ""}
      
      Consider factors such as:
      - Fact-checking standards
      - Editorial independence
      - Historical accuracy
      - Bias level (lower scores for highly biased sources)
      - Reputation in journalism
      - Transparency in reporting
      
      Return ONLY a single integer between 0-100 representing the credibility score.
      Examples:
      - 90-100: Highly credible, well-established sources (BBC, Reuters, Associated Press)
      - 70-89: Generally credible sources with good standards
      - 50-69: Mixed credibility, some bias or questionable practices
      - 30-49: Low credibility, significant bias or poor fact-checking
      - 0-29: Very low credibility, unreliable or propaganda sources
      
      Return only the number, nothing else.
    PROMPT

    model = ENV['OPENAI_MODEL'] || "gpt-4o-mini"
    
    begin
      response = client.chat(
        parameters: {
          model: model,
          messages: [
            { role: "system", content: "You are a media credibility expert. Return only a number between 0-100." },
            { role: "user", content: prompt }
          ],
          temperature: 0.3
        }
      )

      if response.dig('choices', 0, 'message', 'content')
        score = response.dig('choices', 0, 'message', 'content').strip.to_i
        score.clamp(0, 100)
      else
        raise "OpenAI API Error: #{response}"
      end
    rescue Faraday::Error => e
      error_body = begin
        JSON.parse(e.response[:body]) if e.response && e.response[:body]
      rescue
        e.response[:body] if e.response
      end
      error_message = error_body.is_a?(Hash) ? error_body['error']&.dig('message') || error_body.to_s : error_body || e.message
      raise "OpenAI API Error: #{error_message}"
    rescue => e
      raise "OpenAI API Error: #{e.message}"
    end
  end
end

