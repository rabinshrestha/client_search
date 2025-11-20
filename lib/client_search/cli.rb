# frozen_string_literal: true

module ClientSearch
  class CLI
    DEFAULT_FILE = 'data/clients.json'

    def self.run(args)
      command = args.shift
      case command
      when 'search'
        parse_search_args(args)
      when 'duplicates'
        parse_duplicates_args(args)
      when 'server'
        parse_server_args(args)
      else
        show_help
      end
    end

    def self.parse_search_args(args)
      file_path = DEFAULT_FILE
      field = nil
      query = nil

      while args.any?
        arg = args.shift
        case arg
        when '--file', '-f'
          file_path = args.shift
          raise 'File path required after --file' if file_path.nil?
        when '--full_name'
          field = 'full_name'
        when '--email'
          field = 'email'
        else
          query = arg
          query += " #{args.join(' ')}" if args.any?
          break
        end
      end

      raise 'Search query is required' if query.nil? || query.strip.empty?

      run_search(query, file_path: file_path, field: field)
    end

    def self.parse_duplicates_args(args)
      file_path = DEFAULT_FILE

      while args.any?
        arg = args.shift
        case arg
        when '--file', '-f'
          file_path = args.shift
          raise 'File path required after --file' if file_path.nil?
        end
      end

      run_duplicates(file_path: file_path)
    end

    def self.parse_server_args(args)
      port = 4567
      file_path = DEFAULT_FILE

      while args.any?
        arg = args.shift
        case arg
        when '--port', '-p'
          port = args.shift.to_i
          raise 'Port number required after --port' if port.zero?
        when '--file', '-f'
          file_path = args.shift
          raise 'File path required after --file' if file_path.nil?
        end
      end

      run_server(port: port, file_path: file_path)
    end

    def self.load_clients(file_path = DEFAULT_FILE)
      JsonLoader.load(file_path)
    end

    def self.run_search(query, file_path: DEFAULT_FILE, field: nil)
      clients = load_clients(file_path)
      results = SearchService.new(clients).search(query, field: field)

      if results.empty?
        puts 'No client found'
      else
        results.each do |result|
          puts "[#{result['id']}] - #{result['full_name']} — #{result['email']}"
        end
      end
    end

    def self.run_duplicates(file_path: DEFAULT_FILE)
      clients = load_clients(file_path)
      dupes = DuplicateFinderService.new(clients).duplicates

      if dupes.empty?
        puts 'No duplicate emails found'
      else
        puts 'Duplicate emails found:'
        dupes.each do |email, list|
          puts email
          list.each { |client| puts "  [#{client['id']}] - #{client['full_name']}" }
        end
      end
    end

    def self.run_server(port: 4567, file_path: DEFAULT_FILE)
      require_relative 'api_server'
      ApiServer.run(port: port, file_path: file_path)
    end

    def self.show_help
      puts 'Client Search Tool'
      puts ''
      puts 'Usage:'
      puts '  client_search search [OPTIONS] <query>'
      puts '  client_search duplicates [OPTIONS]'
      puts '  client_search server [OPTIONS]'
      puts ''
      puts 'Search Options:'
      puts '  --file, -f <path>    Custom JSON file path'
      puts '  --full_name          Search by full_name field only'
      puts '  --email              Search by email field only'
      puts ''
      puts 'Duplicates Options:'
      puts '  --file, -f <path>    Custom JSON file path'
      puts ''
      puts 'Server Options:'
      puts '  --port, -p <port>    Server port (default: 4567)'
      puts '  --file, -f <path>    Custom JSON file path'
      puts ''
      puts 'Examples:'
      puts '  client_search search "john"'
      puts '  client_search search --full_name "john"'
      puts '  client_search search --email "gmail.com" --file custom.json'
      puts '  client_search duplicates --file custom.json'
      puts '  client_search server --port 3000'
    end
  end
end
