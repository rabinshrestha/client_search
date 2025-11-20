# frozen_string_literal: true

require 'spec_helper'

RSpec.describe ClientSearch::CLI do
  let(:clients) do
    [
      { "id" => 1, "full_name" => "John Doe", "email" => "john@gmail.com" },
      { "id" => 2, "full_name" => "Jane Smith", "email" => "jane@yahoo.com" },
      { "id" => 3, "full_name" => "Another Jane", "email" => "jane@yahoo.com" }
    ]
  end

  before do
    allow(ClientSearch::JsonLoader).to receive(:load).and_return(clients)
  end

  describe ".run" do
    context "when called with 'search'" do
      it "prints results for a matching query" do
        expect do
          described_class.run(["search", "jane"])
        end.to output(
           <<~OUTPUT
             [2] - Jane Smith — jane@yahoo.com
             [3] - Another Jane — jane@yahoo.com
          OUTPUT
        ).to_stdout
      end

      it "prints message when no matches" do
        expect do
          described_class.run(["search", "jpt"])
        end.to output("No client found\n").to_stdout
      end
    end

    context "when called with 'duplicates'" do
      it "prints duplicates when found" do
        expect do
          described_class.run(["duplicates"])
        end.to output(
          <<~OUTPUT
            Duplicate emails found:
            jane@yahoo.com
              [2] - Jane Smith
              [3] - Another Jane
          OUTPUT
        ).to_stdout
      end

      it "prints message when no duplicates" do
        allow(ClientSearch::JsonLoader).to receive(:load).and_return([
          { "email" => "unique@mail.com", "id" => 1 }
        ])

        expect do
          described_class.run(["duplicates"])
        end.to output("No duplicate emails found\n").to_stdout
      end
    end

    context "when called with unknown command" do
      it "prints usage instructions" do
        expect do
          described_class.run(["unknown"])
        end.to output(
          <<~OUTPUT
            Available options:
              client_search search [name]
              client_search duplicates
          OUTPUT
        ).to_stdout
      end
    end
  end

  describe ".load_clients" do
    it "delegates to Loader.load" do
      expect(ClientSearch::JsonLoader).to receive(:load).with("data/clients.json")
      described_class.load_clients
    end
  end
end
