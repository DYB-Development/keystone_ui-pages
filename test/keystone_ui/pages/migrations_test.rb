# frozen_string_literal: true

require "test_helper"

class KeystoneUi::Pages::MigrationsTest < Minitest::Test
  def test_the_migrations_give_a_pages_table_and_keep_page_versions_in_lineage
    tables = ActiveRecord::Base.connection.tables

    assert_equal [ true, true ], [ tables.include?("keystone_ui_pages_pages"), tables.include?("lineage_versions") ]
  end
end
