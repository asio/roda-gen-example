# frozen_string_literal: true

require 'spec_helper'

# LocaleKit 302s bare GETs to /<locale>/…, so the specs target /en/ directly
RSpec.describe '/widgets routes' do
  describe 'GET /widgets' do
    it 'renders the index' do
      Widget.create(name: 'alpha')
      Widget.create(name: 'beta')

      get '/en/widgets'
      expect(last_response.status).to eq(200)
      expect(last_response.body).to include('alpha', 'beta')
    end

    it 'shows an empty state when no records exist' do
      # The suite never truncates between examples, empty the table here
      Widget.dataset.delete
      get '/en/widgets'
      expect(last_response.body).to include('No widgets yet')
    end
  end

  describe 'GET /widgets/:id' do
    it 'renders the record' do
      record = Widget.create(name: 'gamma')

      get "/en/widgets/#{record.id}"
      expect(last_response.status).to eq(200)
      expect(last_response.body).to include('gamma')
    end

    it '404s on an unknown id' do
      get '/en/widgets/99999'
      expect(last_response.status).to eq(404)
    end
  end
end
