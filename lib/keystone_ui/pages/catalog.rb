# frozen_string_literal: true

module KeystoneUi
  module Pages
    class Catalog
      Element = Data.define(:key, :name, :component, :fields, :body, :icon, :group, :align, :placed, :pdf, :prepare)

      def initialize
        @elements = {}
      end

      def register(key:, name:, component:, fields:, body: nil, icon: nil, group: nil, align: nil, placed: false, pdf: nil, prepare: nil)
        @elements[key.to_sym] = Element.new(key: key.to_sym, name: name, component: component, fields: fields, body: body, icon: icon, group: group, align: align, placed: placed, pdf: pdf, prepare: prepare)
      end

      def leave_out(*keys)
        keys.each { |key| @elements.delete(key.to_sym) }
      end

      def without(*keys)
        Catalog.new.tap { |copy| elements.each { |element| copy.add(element) unless keys.include?(element.key) } }
      end

      def without_option(key, field_key, option)
        Catalog.new.tap do |copy|
          elements.each do |element|
            copy.add(element.key == key ? element.with(fields: element.fields.map { |field| field[:key] == field_key ? field.merge(options: field[:options] - [ option ]) : field }) : element)
          end
        end
      end

      def elements
        @elements.values
      end

      def find(key)
        @elements[key.to_sym]
      end

      protected

      def add(element)
        @elements[element.key] = element
      end
    end
  end
end
