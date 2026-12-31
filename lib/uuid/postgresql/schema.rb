require "uuid/postgresql/type"

module Uuid
  module Postgresql
    # Reads PostgreSQL's native uuid columns as base36, arrays of them included.
    # Rails already creates and dumps the columns.
    module TypeMap
      def initialize_type_map(map)
        super
        map.register_type "uuid", Type.new
      end
    end

    # Rails' default for a uuid primary key is gen_random_uuid(), a version 4.
    # uuidv7() needs PostgreSQL 18.
    module PrimaryKey
      def primary_key(name, type = :primary_key, **options)
        options = options.reverse_merge(default: "uuidv7()") if type == :uuid
        super
      end
    end

    # Foreign keys follow the primary keys: uuid unless a migration says
    # otherwise.
    module TableDefinition
      include PrimaryKey

      def references(*args, **options)
        super(*args, **options.reverse_merge(type: :uuid))
      end
      alias belongs_to references
    end

    module AddReference
      def add_reference(table_name, ref_name, **options)
        super(table_name, ref_name, **options.reverse_merge(type: :uuid))
      end
      alias add_belongs_to add_reference
    end
  end
end
