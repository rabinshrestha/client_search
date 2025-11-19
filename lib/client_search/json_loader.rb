# frozen_string_literal: true

require "json"

module ClientSearch
  class JsonLoader
    def self.load(file_path)
      raise "File not found: #{file_path}" unless File.exist?(file_path)

      JSON.parse(File.read(file_path))
    rescue JSON::ParserError
      raise "Invalid JSON file"
    end
  end
end
