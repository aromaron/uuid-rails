module Uuid
  module Sqlite
    # Teaches the SQLite adapter that blob(16) columns are uuids, so `id: :uuid`,
    # `t.uuid` and `t.references` create them and schema.rb dumps them back.
    module Adapter
      extend ActiveSupport::Concern

      def lookup_cast_type(sql_type)
        if sql_type == "blob(16)"
          ActiveRecord::Type.lookup(:uuid, adapter: :sqlite3)
        else
          super
        end
      end

      def fetch_type_metadata(sql_type)
        if sql_type == "blob(16)"
          ActiveRecord::ConnectionAdapters::SqlTypeMetadata.new(sql_type: sql_type, type: :uuid, limit: 16)
        else
          super
        end
      end

      class_methods do
        def native_database_types
          @native_database_types_with_uuid ||= super.merge(uuid: { name: "blob", limit: 16 })
        end
      end
    end

    module SchemaDumper
      def schema_type(column)
        if column.sql_type == "blob(16)"
          :uuid
        else
          super
        end
      end
    end

    # Foreign keys follow the primary keys: binary unless a migration says
    # otherwise. Rails' SQLite adapter forces `type: :integer` on references, so
    # these go in front of the SQLite classes.
    module TableDefinition
      def references(*args, **options)
        super(*args, **options.reverse_merge(type: :uuid))
      end
      alias belongs_to references

      def uuid(*names, **options)
        names.each { |name| column(name, :uuid, **options) }
      end
    end

    module AddReference
      def add_reference(table_name, ref_name, **options)
        super(table_name, ref_name, **options.reverse_merge(type: :uuid))
      end
      alias add_belongs_to add_reference
    end
  end
end
