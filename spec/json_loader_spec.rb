# frozen_string_literal: true

require 'spec_helper'

RSpec.describe ClientSearch::JsonLoader do
  let(:valid_file) { 'spec/fixtures/clients.json' }

  it 'loads valid JSON' do
    data = ClientSearch::JsonLoader.load(valid_file)
    expect(data).to be_an(Array)
    expect(data.first).to include('full_name')
  end

  it 'raises error for missing file' do
    expect { ClientSearch::JsonLoader.load('missing.json') }.to raise_error(/File not found/)
  end

  it 'raises error for invalid JSON' do
    expect { ClientSearch::JsonLoader.load('spec/fixtures/invalid.json') }
      .to raise_error('Invalid JSON file')
  end
end
