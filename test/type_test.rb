require "test_helper"

class TypeTest < ActiveSupport::TestCase
  Type = ActiveRecord::Type::Uuid

  test "canonical uuid strings cast to base36 and round trip through the database" do
    canonical = "0190a5b2-7c3e-7def-8abc-0123456789ab"
    account = Account.create!(id: canonical, name: "Canonical")

    assert_match Type::BASE36_FORMAT, account.id
    assert_equal canonical.delete("-"), Type.base36_to_hex(account.id)
    assert_equal account, Account.find(canonical)
    assert_equal account, Account.find(account.id)
  end

  test "the zero uuid and the largest uuid round trip" do
    [ "00000000-0000-0000-0000-000000000000", "ffffffff-ffff-ffff-ffff-ffffffffffff" ].each do |canonical|
      account = Account.create!(id: canonical, name: canonical)

      assert_equal 25, account.id.length
      assert_equal account.id, Account.find(account.id).id
      assert_equal canonical.delete("-"), Type.base36_to_hex(account.reload.id)
    end
  end

  test "ids are stored as 16 bytes" do
    account = Account.create!(name: "Bytes")
    stored = Account.connection.select_value("SELECT id FROM accounts WHERE name = 'Bytes'")

    if postgresql?
      assert_equal 16, Account.connection.select_value("SELECT pg_column_size(id) FROM accounts WHERE name = 'Bytes'")
      assert_equal account.id, Type.new.cast(stored)
    else
      assert_equal 16, stored.bytesize
      assert_equal account.id, Type.hex_to_base36(stored.unpack1("H*"))
    end
  end

  test "generated ids are version 7 and keep creation order within one millisecond" do
    ids = Array.new(1000) { Type.generate }

    assert_equal ids.sort, ids
    assert_equal ids.uniq, ids
    ids.each { |id| assert_equal "7", Type.base36_to_hex(id)[12] }
  end

  test "records created together sort in creation order" do
    created = Array.new(50) { |i| Account.create!(name: "a#{i}") }

    assert_equal created.map(&:id), Account.where(id: created).order(:id).pluck(:id)
  end

  test "malformed ids cast to nil and find nothing" do
    Account.create!(name: "Present")
    malformed = [
      "short",
      "0" * 26,
      "0" * 24,
      "z" * 25, # over 2^128, would pack to 17 bytes
      "03HFPUYR9KG2SP13JHOPDF2MW", # uppercase
      "03hfpuyr9kg2sp13jhopdf2_w", # underscore, which Integer#to_i accepts
      "0190a5b2-7c3e-7def-8abc-0123456789az",
      "",
      " ",
      12,
      :"03hfpuyr9kg2sp13jhopdf2mw"
    ]

    malformed.each do |id|
      assert_nil Type.new.cast(id), "#{id.inspect} should cast to nil"
      assert_nil Account.find_by(id: id), "#{id.inspect} should find nothing"
      assert_raises(ActiveRecord::RecordNotFound) { Account.find(id) }
    end
  end

  test "the largest base36 value that fits in 128 bits is accepted, one more is not" do
    largest = (2**128 - 1).to_s(36)

    assert_equal largest, Type.new.cast(largest)
    assert_nil Type.new.cast((2**128).to_s(36).rjust(25, "0"))
  end
end
