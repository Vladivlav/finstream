require "yaml"

class CurrencyRegistry
  CONFIG_PATH = Rails.root.join("config/currencies.yml")

  def self.all
    @all ||= YAML.load_file(CONFIG_PATH).transform_keys(&:to_s)
  end

  def self.active
    all.select { |_, attrs| attrs["active"] }
  end

  def self.find(code)
    all[code.to_s.upcase]
  end

  def self.valid?(code)
    active.key?(code.to_s.upcase)
  end

  def self.symbol_for(code)
    find(code)&.dig("symbol")
  end

  def self.precision_for(code)
    find(code)&.dig("precision") || 2
  end
end
