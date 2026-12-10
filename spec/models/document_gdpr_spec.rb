# frozen_string_literal: true

require 'spec_helper'
require_relative '../../lib/gdpr'

RSpec.describe Document do
  let(:account) do
    Account.create(email: Faker::Internet.email(name: "upl-#{SecureRandom.hex(4)}"), status_id: 2)
  end

  def create_document(body: 'hello world', name: 'hello.txt')
    record = Document.new(account_id: account.id)
    record.file_attacher.attach(StringIO.new(body), metadata: { 'filename' => name })
    record.file_attacher.create_derivatives
    record.save_changes
    record
  end

  it 'exports upload metadata, never the bytes' do
    create_document
    rows = Gdpr.export(account)[:documents]
    expect(rows.first).to include(filename: 'hello.txt', size: 11)
  end

  it 'moves the original and its thumb to trash and deletes the rows at erasure' do
    record = create_document(body: Vips::Image.black(1, 1).write_to_buffer('.png'), name: 'dot.png')
    ids = [record.file.id, record.file(:thumb).id]

    Gdpr.erase!(account)

    expect(described_class.where(account_id: account.id).count).to eq(0)
    ids.each do |id|
      expect(Shrine.storages[:store].exists?(id)).to be(false)
      expect(Shrine.storages[:trash].exists?("store/#{id}")).to be(true)
    end
  end

  it 'moves the files back out of trash when the erase transaction fails' do
    record = create_document
    id = record.file.id
    allow(AuditLog).to receive(:record).and_raise(Sequel::DatabaseError, 'audit down')

    expect { Gdpr.erase!(account) }.to raise_error(Sequel::DatabaseError)

    expect(described_class.where(account_id: account.id).count).to eq(1)
    expect(Shrine.storages[:store].exists?(id)).to be(true)
    expect(Shrine.storages[:trash].exists?("store/#{id}")).to be(false)
  end
end
