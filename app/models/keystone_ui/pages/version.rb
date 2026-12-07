# frozen_string_literal: true

module KeystoneUi
  module Pages
    class Version < Lineage::Version
      default_scope { where(record_type: "KeystoneUi::Pages::Page") }

      belongs_to :page, class_name: "KeystoneUi::Pages::Page", foreign_key: :record_id

      alias_attribute :page_id, :record_id

      def title
        document["title"]
      end
    end
  end
end
