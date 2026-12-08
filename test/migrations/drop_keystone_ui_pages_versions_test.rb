# frozen_string_literal: true

require "test_helper"
require "open3"

class DropKeystoneUiPagesVersionsTest < ActiveSupport::TestCase
  def upgraded(stop_at_move:)
    script = <<~RUBY
      require "bundler/setup"
      require "tmpdir"
      ENV["RAILS_ENV"] = "test"
      require "./test/dummy/config/environment"

      Dir.mktmpdir do |dir|
        ActiveRecord::Base.establish_connection(adapter: "sqlite3", database: File.join(dir, "upgraded.sqlite3"))
        ActiveRecord::Migration.verbose = false
        connection = ActiveRecord::Base.connection
        migrations = ActiveRecord::MigrationContext.new([ "db/migrate", Lineage::Engine.root.join("db/migrate").to_s ])
        migrations.migrate(#{stop_at_move ? 20261207192615 : 20261203224123})
        connection.execute("INSERT INTO keystone_ui_pages_pages (name, slug, document, created_at, updated_at) VALUES ('Pricing', 'pricing', '{}', '2026-11-04', '2026-11-04')")
        connection.execute(%q(INSERT INTO keystone_ui_pages_versions (page_id, number, document, status, created_at, updated_at) SELECT id, 1, '{"title":"First"}', 'live', '2026-11-04', '2026-11-04' FROM keystone_ui_pages_pages))
        begin
          migrations.migrate
        rescue StandardError
          nil
        end
        puts connection.table_exists?(:keystone_ui_pages_versions)
      end
    RUBY
    Open3.capture2e(RbConfig.ruby, "-e", script, chdir: KeystoneUi::Pages::Engine.root.to_s).first.strip.lines.last.strip
  end

  test "after a host app upgrades and runs its migrations, the old page versions table is gone" do
    assert_equal "false", upgraded(stop_at_move: false)
  end

  test "a page version not yet in lineage's versions table keeps the old table in place" do
    assert_equal "true", upgraded(stop_at_move: true)
  end
end
