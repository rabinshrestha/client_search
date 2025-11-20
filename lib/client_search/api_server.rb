# frozen_string_literal: true

require 'json'

module ClientSearch
  # ApiServer class - dynamically inherits from Sinatra::Base when needed
  class ApiServer
    def self.run(port: 4567, file_path: 'data/clients.json')
      require 'sinatra/base'
      require 'rack'
      require 'webrick'
      
      # Create a Sinatra app class dynamically
      app_class = Class.new(Sinatra::Base) do
        set :show_exceptions, false
        set :raise_errors, false

        def initialize(file_path:, **options)
          super(options)
          @file_path = file_path
          @clients_cache = nil
          @cache_timestamp = nil
        end

        before do
          content_type :json
          # Reload cache if file has been modified
          if @cache_timestamp.nil? || File.mtime(@file_path) > @cache_timestamp
            @clients_cache = JsonLoader.load(@file_path)
            @cache_timestamp = File.mtime(@file_path)
          end
        end

        get '/health' do
          { status: 'ok', file: @file_path }.to_json
        end

        get '/clients' do
          query = params['q']
          field = params['field']
          
          if query.nil? || (query.respond_to?(:strip) && query.strip.empty?)
            @clients_cache.to_json
          else
            results = SearchService.new(@clients_cache).search(query, field: field)
            {
              query: query,
              field: field,
              count: results.size,
              results: results
            }.to_json
          end
        end

        get '/clients/:id' do
          client = @clients_cache.find { |c| c['id'].to_s == params['id'] }
          
          if client
            client.to_json
          else
            status 404
            { error: 'Client not found' }.to_json
          end
        end

        get '/duplicates' do
          dupes = DuplicateFinderService.new(@clients_cache).duplicates
          
          {
            count: dupes.size,
            duplicates: dupes.map do |email, list|
              {
                email: email,
                count: list.size,
                clients: list
              }
            end
          }.to_json
        end

        error do
          status 500
          { error: env['sinatra.error'].message }.to_json
        end
      end
      
      puts "Starting API server on port #{port} with file: #{file_path}"
      puts "API endpoints:"
      puts "  GET /health"
      puts "  GET /clients?q=<query>&field=<field>"
      puts "  GET /clients/:id"
      puts "  GET /duplicates"
      puts ""
      
      server = app_class.new(file_path: file_path)
      Rack::Handler::WEBrick.run(server, Port: port, Host: '0.0.0.0')
    end
  end
end

