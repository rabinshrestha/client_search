# frozen_string_literal: true

require 'spec_helper'

RSpec.describe ClientSearch::SearchService do
  let(:clients) do
    [
      { 'full_name' => 'Tony Stark' },
      { 'full_name' => 'John Doe' },
      { 'full_name' => 'John Chamling Rai' }
    ]
  end

  it 'finds data and is case insensitive' do
    s = described_class.new(clients)
    result = s.by_name('joh')
    expect(result.size).to eq(2)
  end

  it 'returns empty array for empty search' do
    expect(described_class.new(clients).by_name('')).to eq([])
  end

  it 'returns empty array for no match' do
    expect(described_class.new(clients).by_name('jpt')).to eq([])
  end
end
