# frozen_string_literal: true

module ClientSearch
  class SearchService
    def initialize(clients)
      @clients = clients
    end

    def by_name(query)
      return [] if query.nil? || query.strip.empty?

      q = query.downcase
      @clients.select { |c| c["full_name"].downcase.include?(q) }
    end

    def by_field(query, field: nil)
       return [] if query.nil? || query.strip.empty?

      q = query.downcase
      
      if field
        field_key = field.to_s
        @clients.select do |c|
          value = c[field_key]
          value && value.to_s.downcase.include?(q)
        end
      else
        # Search across full_name field if no specific field is provided
        @clients.select { |c| c["full_name"].downcase.include?(q) }
      end
    end
  end
end
