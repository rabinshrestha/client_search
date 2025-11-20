# frozen_string_literal: true

require 'spec_helper'

RSpec.describe ClientSearch::DuplicateFinderService do
  subject { described_class.new(clients).duplicates }
 
  context 'for valid case' do
    let(:clients) do
      [
        { "full_name" => "Loren Ipsum", "email" => "loren@test.com", "id" => 1 },
        { "full_name" => "Test Ipsum", "email" => "loren@test.com", "id" => 2 },
        { "full_name" => "Chamling Rai", "email" => "cham@test.com", "id" => 3 },
        { "full_name" => "Super Ipsum", "email" => "loren@test.com", "id" => 4 },
      ]
    end

    it "detects duplicates" do
      expect(subject.keys).to include("loren@test.com")
      expect(subject["loren@test.com"].size).to eq(3)
    end
  end

  context 'for no duplicate case' do
    let(:clients) do 
      [
        { "full_name" => "Test Name", "email" => "test@x.com", "id" => 3}
      ]
    end

    it "returns empty for no duplicates" do
      expect(subject).to eq({})
    end
  end
end
