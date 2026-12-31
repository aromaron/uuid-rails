require "test_helper"

# What only PostgreSQL has: the native type, database defaults and arrays.
class PostgresqlTest < ActiveSupport::TestCase
  self.use_transactional_tests = false

  setup do
    skip "PostgreSQL only" unless postgresql?
    @connection = ActiveRecord::Base.connection
  end

  teardown do
    if postgresql?
      %i[gadgets widgets].each { |table| @connection.drop_table table, if_exists: true }
      Account.where("name LIKE 'pg %'").delete_all
    end
  end

  test "a row inserted without Active Record gets a uuidv7" do
    @connection.execute("INSERT INTO accounts (name) VALUES ('pg raw')")
    id = Account.find_by!(name: "pg raw").id

    assert_match ActiveRecord::Type::Uuid::BASE36_FORMAT, id
    assert_equal "7", ActiveRecord::Type::Uuid.base36_to_hex(id)[12]
  end

  test "insert_all without ids returns base36 ones" do
    ids = Account.insert_all!([ { name: "pg one" }, { name: "pg two" } ], returning: :id).rows.flatten

    assert_equal 2, ids.uniq.size
    assert_equal Account.where("name LIKE 'pg %'").pluck(:id).sort, ids.map { |id| Account.type_for_attribute(:id).cast(id) }.sort
  end

  test "primary keys default to uuidv7() and an explicit default wins" do
    @connection.create_table(:widgets, id: :uuid)
    @connection.create_table(:gadgets, id: :uuid, default: nil)

    assert_equal "uuidv7()", default_function(:accounts)
    assert_equal "uuidv7()", default_function(:widgets)
    assert_nil default_function(:gadgets)
    assert_includes dump_schema, 'create_table "widgets", id: :uuid, default: -> { "uuidv7()" }'
    assert_includes dump_schema, 'create_table "gadgets", id: :uuid, default: nil'
  end

  test "change_table adds a uuidv7() primary key" do
    @connection.create_table(:widgets, id: false) { |t| t.string :name }
    @connection.change_table(:widgets) { |t| t.primary_key :id, :uuid }

    assert_equal "uuidv7()", default_function(:widgets)
  end

  test "a literal default and an array of uuids read as base36 and survive the dump" do
    canonical = "0190a5b2-7c3e-7def-8abc-0123456789ab"
    @connection.create_table(:widgets, id: :uuid) { |t| t.uuid :token, default: canonical; t.uuid :tokens, array: true, default: [] }
    widget = Class.new(ActiveRecord::Base) { self.table_name = "widgets" }
    base36 = ActiveRecord::Type::Uuid.new.cast(canonical)

    record = widget.create!(tokens: [ canonical, base36 ])
    assert_equal base36, widget.new.token
    assert_equal [ base36, base36 ], record.reload.tokens

    dump = dump_schema
    ActiveRecord::Schema.verbose = false
    eval(dump) # rubocop:disable Security/Eval
    assert_equal dump, dump_schema
    widget.reset_column_information
    assert_equal base36, widget.new.token
  ensure
    load Rails.root.join("db/schema.rb") if postgresql?
  end

  test "foreign keys, joins and grouping match on the native column" do
    @connection.add_foreign_key :posts, :accounts
    account = Account.create!(name: "pg owner")
    post = Post.create!(account: account, title: "pg")

    assert_equal [ post ], Post.joins(:account).where(accounts: { id: account.id })
    assert_equal({ account.id => 1 }, Post.where(account: account).group(:account_id).count)
    assert_raises(ActiveRecord::InvalidForeignKey) { post.update_columns(account_id: ActiveRecord::Type::Uuid.generate) }
  ensure
    if postgresql?
      Post.where(title: "pg").destroy_all
      @connection.remove_foreign_key :posts, :accounts, if_exists: true
    end
  end

  test "ids are readable in the SQL log" do
    refute_predicate Account.type_for_attribute(:id), :binary?
  end

  private
    def default_function(table)
      @connection.columns(table).find { |column| column.name == "id" }.default_function
    end

    def dump_schema
      ActiveRecord::SchemaDumper.dump(ActiveRecord::Base.connection_pool, StringIO.new).string
    end
end
