require "test_helper"

class SchemaTest < ActiveSupport::TestCase
  self.use_transactional_tests = false

  setup do
    @connection = ActiveRecord::Base.connection
  end

  teardown do
    %i[widgets parts].each { |table| @connection.drop_table table, if_exists: true }
  end

  test "references, belongs_to, add_reference and t.uuid default to blob(16)" do
    @connection.create_table(:widgets, id: :uuid) { |t| t.references :account; t.belongs_to :post; t.uuid :token, :other }
    @connection.create_table(:parts, id: :uuid)
    @connection.add_reference :parts, :widget
    @connection.add_belongs_to :parts, :account

    %w[id account_id post_id token other].each { |column| assert_equal "blob(16)", sql_type(:widgets, column), column }
    %w[id widget_id account_id].each { |column| assert_equal "blob(16)", sql_type(:parts, column), column }
  end

  test "an explicit type on a reference wins" do
    @connection.create_table(:widgets, id: :uuid) { |t| t.references :tag, type: :integer }

    assert_equal "INTEGER", sql_type(:widgets, "tag_id")
  end

  test "schema.rb dumps uuid columns as uuid and loads them back" do
    dump = dump_schema

    assert_match(/create_table "accounts", id: :uuid/, dump)
    assert_match(/t\.uuid "account_id", null: false/, dump)
    assert_match(/t\.uuid "external_id"/, dump)
    assert_match(/create_table "tags", force: :cascade/, dump)

    before = columns
    ActiveRecord::Schema.verbose = false
    eval(dump) # rubocop:disable Security/Eval
    assert_equal before, columns
    assert_equal dump, dump_schema
  ensure
    load Rails.root.join("db/schema.rb")
  end

  private
    def sql_type(table, column)
      @connection.columns(table).find { |c| c.name == column }.sql_type
    end

    def dump_schema
      ActiveRecord::SchemaDumper.dump(ActiveRecord::Base.connection_pool, StringIO.new).string
    end

    def columns
      @connection.tables.sort.to_h { |table| [ table, @connection.columns(table).map { |c| [ c.name, c.sql_type, c.type ] } ] }
    end
end
