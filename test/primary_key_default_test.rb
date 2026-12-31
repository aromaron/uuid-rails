require "test_helper"

# The id default hooks apply_pending_attribute_modifications, a Rails
# internal. If a Rails upgrade stops calling it, these fail.
class PrimaryKeyDefaultTest < ActiveSupport::TestCase
  test "new records have an id before they are saved" do
    account = Account.new

    assert_match ActiveRecord::Type::Uuid::BASE36_FORMAT, account.id
    assert_not_equal account.id, Account.new.id
  end

  test "the saved id is the one assigned on new" do
    account = Account.new(name: "Kept")
    id = account.id
    account.save!

    assert_equal id, account.reload.id
  end

  test "an id given by the caller wins" do
    id = ActiveRecord::Type::Uuid.generate

    assert_equal id, Account.create!(id: id, name: "Given").id
  end

  test "tables with integer keys are left alone" do
    tag = Tag.create!(name: "integer")

    assert_nil Tag.new.id
    assert_kind_of Integer, tag.id
  end

  test "Active Storage and Action Text records get ids" do
    post = Post.create!(account: accounts(:acme), title: "With files", body: "<p>Hi</p>")
    post.cover.attach(io: StringIO.new("cover"), filename: "cover.txt")

    assert_match ActiveRecord::Type::Uuid::BASE36_FORMAT, post.cover.attachment.id
    assert_match ActiveRecord::Type::Uuid::BASE36_FORMAT, post.cover.blob.id
    assert_match ActiveRecord::Type::Uuid::BASE36_FORMAT, post.body.id
    assert_equal post.id, post.cover.attachment.record_id
    assert_equal post.id, post.body.reload.record_id
  end
end
