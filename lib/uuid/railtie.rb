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

      # One block per supported adapter. Only SQLite is supported today; another
      # adapter would add lib/uuid/<adapter>/ and its own block here.
      ActiveSupport.on_load(:active_record_sqlite3adapter) do
        require "active_record/type/uuid"
        require "uuid/sqlite/schema"
        ActiveRecord::Type.register(:uuid, ActiveRecord::Type::Uuid, adapter: :sqlite3)
        ActiveRecord::ConnectionAdapters::SQLite3Adapter.prepend(Uuid::Sqlite::Adapter, Uuid::Sqlite::AddReference)
        ActiveRecord::ConnectionAdapters::SQLite3::TableDefinition.prepend(Uuid::Sqlite::TableDefinition)
        ActiveRecord::ConnectionAdapters::SQLite3::SchemaDumper.prepend(Uuid::Sqlite::SchemaDumper)
      end

      ActiveSupport.on_load(:active_record_fixture_set) do
        require "uuid/fixture_set"
        singleton_class.prepend(Uuid::FixtureSet)
      end
    end
  end
end
