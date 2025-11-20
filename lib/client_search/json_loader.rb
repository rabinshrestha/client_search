# frozen_string_literal: true

require 'json'

module ClientSearch
  class JsonLoader
    # Streaming threshold: use streaming for files larger than 10MB
    STREAMING_THRESHOLD = 10 * 1024 * 1024 # 10MB
    # Chunk size for reading large files
    CHUNK_SIZE = 1024 * 1024 # 1MB chunks

    def self.load(file_path)
      raise "File not found: #{file_path}" unless File.exist?(file_path)

      file_size = File.size(file_path)
      
      if file_size > STREAMING_THRESHOLD
        load_streaming(file_path)
      else
        load_simple(file_path)
      end
    rescue JSON::ParserError => e
      raise "Invalid JSON file: #{e.message}"
    end

    private

    def self.load_simple(file_path)
      # For smaller files, use standard JSON parsing
      JSON.parse(File.read(file_path))
    end

    def self.load_streaming(file_path)
      # For large files, read in chunks to reduce memory pressure
      # This approach reads the file in chunks but still parses the full JSON
      # For true streaming of JSON arrays, consider using yajl-ruby or oj with streaming support
      buffer = String.new
      
      File.open(file_path, 'r') do |file|
        while chunk = file.read(CHUNK_SIZE)
          buffer << chunk
        end
      end
      
      # Parse the complete buffer
      JSON.parse(buffer)
    end
  end
end
