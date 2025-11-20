# frozen_string_literal: true

require 'spec_helper'

RSpec.describe ClientSearch::SearchService do
  let(:clients) do
    [
      { 'full_name' => 'Tony Stark' },
      { 'full_name' => 'John Doe' },
      { 'full_name' => 'John Chamling Rai' },
      { 'full_name' => 'Henry Walker', 'email' => 'henry.walker@zoho.com' }
    ]
  end

  subject { described_class.new(clients) }

  it 'finds data and is case insensitive' do
    result = subject.by_name('joh')
    expect(result.size).to eq(2)
  end

  it 'returns empty array for empty search' do
    expect(subject.by_name('')).to eq([])
  end

  it 'returns empty array for no match' do
    expect(subject.by_name('jpt')).to eq([])
  end

  it 'finds data for by_field method for full_name' do
    result = subject.by_field('joh', field: 'full_name')
    expect(result.size).to eq(2)
  end

  it 'finds data for by_field method for email' do
    result = subject.by_field('henry', field: 'email')
    expect(result.size).to eq(1)
  end
end
