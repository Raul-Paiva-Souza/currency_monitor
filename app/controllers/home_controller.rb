require "net/http"
require "json"

class HomeController < ApplicationController
  DEFAULT_CURRENCIES = [ "USD-BRL", "EUR-BRL", "BTC-BRL", "JPY-BRL", "CNY-BRL", "INR-BRL" ]

  CODE_TO_NAME = {
    "USD-BRL" => "Dólar Americano",
    "EUR-BRL" => "Euro",
    "BTC-BRL" => "Bitcoin",
    "JPY-BRL" => "Iene Japonês",
    "CNY-BRL" => "Yuan Chinês",
    "INR-BRL" => "Rúpia Indiana"
  }

  def index
    selected_currencies = params[:currencies] || DEFAULT_CURRENCIES

    currency_data = {}

    selected_currencies.each do |code|
      url = URI("https://economia.awesomeapi.com.br/json/daily/#{code}/30")
      response = Net::HTTP.get(url)
      data = JSON.parse(response)

      hash = {}
      data.each do |entry|
        date = Time.at(entry["timestamp"].to_i).strftime("%Y-%m-%d")
        hash[date] = entry["high"].to_f
      end

      currency_data[code] = hash
    end


    # Interseção de datas entre as moedas para alinhar o gráfico
    common_dates = currency_data.values.map(&:keys).reduce(:&) || []

    @chart_data = currency_data.map do |code, data|
      aligned_data = common_dates.map { |date| [ date, data[date] ] }.to_h
      { name: code, data: aligned_data }
    end
  end
end
