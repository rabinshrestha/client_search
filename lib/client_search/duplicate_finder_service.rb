# frozen_string_literal: true

module ClientSearch
  class DuplicateFinderService
    def initialize(clients)
      @clients = clients
    end

    def duplicates
      grouped = @clients.group_by { |c| c['email'] }
      grouped.select { |_email, list| list.size > 1 }
    end
  end
end
