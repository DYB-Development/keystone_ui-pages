# frozen_string_literal: true

require "test_helper"
require "open3"

class MoveKeystoneUiPagesVersionsOntoLineageTest < ActiveSupport::TestCase
  MIGRATE_A_PAGE_WITH_VERSIONS = <<~RUBY
    require "bundler/setup"
    require "tmpdir"
    ENV["RAILS_ENV"] = "test"
    require "./test/dummy/config/environment"

    Dir.mktmpdir do |dir|
      ActiveRecord::Base.establish_connection(adapter: "sqlite3", database: File.join(dir, "moved.sqlite3"))
      ActiveRecord::Migration.verbose = false
      connection = ActiveRecord::Base.connection
      migrations = ActiveRecord::MigrationContext.new([ "db/migrate", Lineage::Engine.root.join("db/migrate").to_s ])
      migrations.migrate(20261203224123)
      connection.execute("INSERT INTO lineage_versions (record_type, record_id, public_code, number, document, shape, status, created_at, updated_at) VALUES ('Article', 1, 'taken', 1, '{}', 1, 'live', '2026-11-01', '2026-11-01')")
      connection.execute("INSERT INTO keystone_ui_pages_pages (name, slug, document, created_at, updated_at) VALUES ('Pricing', 'pricing', '{}', '2026-11-04', '2026-11-04')")
      connection.execute(%q(INSERT INTO keystone_ui_pages_versions (page_id, number, document, status, created_at, updated_at) SELECT id, 1, '{"title":"First"}', 'superseded', '2026-11-04', '2026-11-04' FROM keystone_ui_pages_pages))
      connection.execute(%q(INSERT INTO keystone_ui_pages_versions (page_id, number, document, status, created_at, updated_at) SELECT id, 2, '{"title":"Second"}', 'live', '2026-11-05', '2026-11-05' FROM keystone_ui_pages_pages))
      connection.execute("INSERT INTO keystone_ui_pages_pdfs (version_id, values_digest, created_at, updated_at) SELECT id, 'none', '2026-11-05', '2026-11-05' FROM keystone_ui_pages_versions WHERE number = 1")
      migrations.migrate
      versions = connection.select_rows("SELECT number, status, document FROM lineage_versions WHERE record_type = 'KeystoneUi::Pages::Page' ORDER BY number")
      pdf_of = connection.select_value("SELECT lineage_versions.number FROM keystone_ui_pages_pdfs JOIN lineage_versions ON lineage_versions.id = keystone_ui_pages_pdfs.version_id")
      puts({ "versions" => versions, "pdf_of" => pdf_of }.to_json)
    end
  RUBY

  def migrated = @migrated ||= JSON.parse(Open3.capture2e(RbConfig.ruby, "-e", MIGRATE_A_PAGE_WITH_VERSIONS, chdir: KeystoneUi::Pages::Engine.root.to_s).first.lines.last)

  test "a page's versions are still there after the upgrade, with their numbers, statuses and contents" do
    assert_equal [ [ 1, "superseded", { "title" => "First" } ], [ 2, "live", { "title" => "Second" } ] ],
      migrated["versions"].map { |number, status, document| [ number, status, JSON.parse(document) ] }
  end

  test "a PDF printed from a page's earlier version still belongs to that version after the upgrade" do
    assert_equal 1, migrated["pdf_of"]
  end
end
