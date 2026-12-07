# frozen_string_literal: true

class MoveKeystoneUiPagesVersionsOntoLineage < ActiveRecord::Migration[7.1]
  class OldVersion < ActiveRecord::Base
    self.table_name = "keystone_ui_pages_versions"
  end

  class NewVersion < ActiveRecord::Base
    self.table_name = "lineage_versions"
  end

  class Pdf < ActiveRecord::Base
    self.table_name = "keystone_ui_pages_pdfs"
  end

  def up
    remove_foreign_key :keystone_ui_pages_pdfs, :keystone_ui_pages_versions, column: :version_id
    [ OldVersion, NewVersion, Pdf ].each(&:reset_column_information)
    moved = OldVersion.order(:id).to_h { |old| [ old.id, move(old).id ] }
    Pdf.pluck(:id, :version_id).each { |pdf_id, old_id| Pdf.where(id: pdf_id).update_all(version_id: moved.fetch(old_id)) }
    add_foreign_key :keystone_ui_pages_pdfs, :lineage_versions, column: :version_id
    add_index :lineage_versions, :record_id, unique: true, where: "status = 'live' AND record_type = 'KeystoneUi::Pages::Page'",
      name: "index_lineage_versions_on_one_live_keystone_ui_page"
  end

  def down
    raise ActiveRecord::IrreversibleMigration
  end

  private

  def move(old)
    NewVersion.create!(record_type: "KeystoneUi::Pages::Page", record_id: old.page_id, public_code: PublicCode.generate, number: old.number,
      document: old.document, shape: 1, status: old.status, created_at: old.created_at, updated_at: old.updated_at)
  end
end
