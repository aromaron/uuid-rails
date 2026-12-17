require "test_helper"

class FixtureSetTest < ActiveSupport::TestCase
  test "fixture ids are deterministic uuidv7 derived from the label" do
    id = ActiveRecord::FixtureSet.identify(:acme, :uuid)

    assert_equal id, accounts(:acme).id
    assert_equal "7", ActiveRecord::Type::Uuid.base36_to_hex(id)[12]
  end

  test "fixture ids match gruvex's so existing fixtures keep their ids" do
    assert_equal "03ay1pb6x31j0em6alox3ttxc", ActiveRecord::FixtureSet.identify(:one, :uuid)
  end

  test "references to other fixtures resolve to their uuid" do
    assert_equal accounts(:acme), posts(:hello).account
  end

  test "a _uuid label suffix gives the uuid form for any column type" do
    assert_equal ActiveRecord::FixtureSet.identify(:hello, :uuid), ActiveRecord::FixtureSet.identify("hello_uuid")
    assert_equal ActiveRecord::FixtureSet.identify("hello_uuid"), posts(:hello).external_id
  end

  test "fixtures sort like integer fixture ids and before records made in tests" do
    labels = Array.new(500) { |i| "label_#{i}" }
    by_uuid = labels.sort_by { |label| ActiveRecord::FixtureSet.identify(label, :uuid) }
    by_integer = labels.sort_by { |label| Zlib.crc32("fixtures/#{label}") % (2**30 - 1) }

    assert_equal by_integer, by_uuid
    assert_operator Account.create!(name: "new").id, :>, accounts(:acme).id
  end

  test "integer and string columns keep Rails' own identify" do
    assert_equal Zlib.crc32("acme") % ActiveRecord::FixtureSet::MAX_ID, ActiveRecord::FixtureSet.identify(:acme)
    assert_equal Zlib.crc32("acme") % ActiveRecord::FixtureSet::MAX_ID, ActiveRecord::FixtureSet.identify(:acme, :string)
  end
end
