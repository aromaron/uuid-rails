require "rails/railtie"

module Uuid
  class Railtie < Rails::Railtie
    config.app_generators.orm :active_record, primary_key_type: :uuid

    initializer "uuid.active_record" do
      ActiveSupport.on_load(:active_record) do
        require "active_record/type/uuid"
        require "uuid/primary_key_default"
        ActiveRecord::Base.singleton_class.prepend(Uuid::PrimaryKeyDefault)
      end

      # One block per supported adapter, each with its own lib/uuid/<adapter>/.
      ActiveSupport.on_load(:active_record_sqlite3adapter) do
        require "active_record/type/uuid"
        require "uuid/sqlite/schema"
        ActiveRecord::Type.register(:uuid, ActiveRecord::Type::Uuid, adapter: :sqlite3)
        ActiveRecord::ConnectionAdapters::SQLite3Adapter.prepend(Uuid::Sqlite::Adapter, Uuid::Sqlite::AddReference)
        ActiveRecord::ConnectionAdapters::SQLite3::TableDefinition.prepend(Uuid::Sqlite::TableDefinition)
        ActiveRecord::ConnectionAdapters::SQLite3::SchemaDumper.prepend(Uuid::Sqlite::SchemaDumper)
      end

      ActiveSupport.on_load(:active_record_postgresqladapter) do
        require "uuid/postgresql/schema"
        # Rails registers its own :uuid for this adapter, so this one overrides it.
        ActiveRecord::Type.register(:uuid, Uuid::Postgresql::Type, adapter: :postgresql, override: true)
        singleton_class.prepend(Uuid::Postgresql::TypeMap)
        prepend(Uuid::Postgresql::AddReference)
        ActiveRecord::ConnectionAdapters::PostgreSQL::TableDefinition.prepend(Uuid::Postgresql::TableDefinition)
        ActiveRecord::ConnectionAdapters::PostgreSQL::Table.prepend(Uuid::Postgresql::PrimaryKey)
      end

      ActiveSupport.on_load(:active_record_fixture_set) do
        require "uuid/fixture_set"
        singleton_class.prepend(Uuid::FixtureSet)
      end
    end
  end
end
