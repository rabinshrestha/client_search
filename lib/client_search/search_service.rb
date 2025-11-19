# frozen_string_literal: true

module ClientSearch
  class SearchService
    def initialize(clients)
      @clients = clients
    end

    def by_name(query)
      return [] if query.nil? || query.strip.empty?

      q = query.downcase
      @clients.select { |c| c['full_name'].downcase.include?(q) }
    end
  end
end
