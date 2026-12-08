# frozen_string_literal: true

class DropKeystoneUiPagesVersions < ActiveRecord::Migration[7.1]
  class OldVersion < ActiveRecord::Base
    self.table_name = "keystone_ui_pages_versions"
  end

  class NewVersion < ActiveRecord::Base
    self.table_name = "lineage_versions"
  end

  def up
    return unless table_exists?(:keystone_ui_pages_versions)

    raise "#{left_behind.size} page versions are not in lineage's versions table yet, so keystone_ui_pages_versions is kept" if left_behind.any?

    drop_table :keystone_ui_pages_versions
  end

  def down
    raise ActiveRecord::IrreversibleMigration
  end

  private

  def left_behind
    @left_behind ||= OldVersion.pluck(:page_id, :number).reject do |page_id, number|
      NewVersion.exists?(record_type: "KeystoneUi::Pages::Page", record_id: page_id, number: number)
    end
  end
end
