# frozen_string_literal: true

module ClientSearch
  class CLI
    DEFAULT_FILE = 'data/clients.json'

    def self.run(args)
      command = args.shift
      case command
      when 'search'
        query = args.join(' ')
        run_search(query)
      when 'duplicates'
        run_duplicates
      else
        puts 'Available options:'
        puts '  client_search search [name]'
        puts '  client_search duplicates'
      end
    end

    def self.load_clients
      JsonLoader.load(DEFAULT_FILE)
    end

    def self.run_search(query)
      clients = load_clients
      results = SearchService.new(clients).by_field(query)

      if results.empty?
        puts 'No client found'
      else
        results.each do |result|
          puts "[#{result['id']}] - #{result['full_name']} — #{result['email']}"
        end
      end
    end

    def self.run_duplicates
      clients = load_clients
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
  end
end
