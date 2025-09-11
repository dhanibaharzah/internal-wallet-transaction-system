require 'net/http'
require 'json'
require 'uri'
require 'timeout'

class LatestStockPrice
  BASE_URL = 'https://latest-stock-price.p.rapidapi.com'

  def initialize(api_key = nil)
    @api_key = api_key || ENV['RAPIDAPI_KEY']
    raise ArgumentError, 'API key is required' if @api_key.nil?
  end

  # Get price for a single stock symbol
  def price(symbol)
    all_prices = price_all
    stock_data = all_prices.find { |stock| stock['identifier']&.upcase == symbol.upcase }
    stock_data || { error: "Stock symbol '#{symbol}' not found" }
  end

  # Get prices for multiple stock symbols
  def prices(*symbols)
    all_prices = price_all
    symbols.flatten.map do |symbol|
      stock_data = all_prices.find { |stock| stock['identifier']&.upcase == symbol.upcase }
      stock_data || { identifier: symbol, error: "Stock symbol '#{symbol}' not found" }
    end
  end

  # Get prices for all available stocks
  def price_all
    response = make_request("/any")
    parse_response(response)
  end

  private

  def make_request(endpoint, params = {})
    uri = URI("#{BASE_URL}#{endpoint}")
    uri.query = URI.encode_www_form(params) unless params.empty?

    http = Net::HTTP.new(uri.host, uri.port)
    http.use_ssl = true

    request = Net::HTTP::Get.new(uri)
    request['X-RapidAPI-Key'] = @api_key
    request['X-RapidAPI-Host'] = 'latest-stock-price.p.rapidapi.com'

    response = http.request(request)

    case response.code.to_i
    when 200
      response.body
    when 429
      raise StandardError, 'Rate limit exceeded'
    when 401
      raise StandardError, 'Invalid API key'
    when 403
      raise StandardError, 'Access forbidden'
    else
      raise StandardError, "API request failed with status #{response.code}: #{response.body}"
    end
  rescue Timeout::Error, Net::OpenTimeout, Net::ReadTimeout => e
    raise StandardError, 'Request timeout'
  rescue StandardError => e
    raise StandardError, "Network error: #{e.message}"
  end

  def parse_response(response_body)
    JSON.parse(response_body)
  rescue JSON::ParserError
    raise StandardError, 'Invalid JSON response'
  end
end
