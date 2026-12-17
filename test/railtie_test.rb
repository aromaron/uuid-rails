require "test_helper"
require "rails/generators"

class RailtieTest < ActiveSupport::TestCase
  test "generated model migrations use uuid primary keys" do
    Rails.application.load_generators

    Dir.mktmpdir do |dir|
      capture_io do
        Rails::Generators.invoke "active_record:model", [ "Widget", "post:references" ], destination_root: dir, behavior: :invoke
      end
      migration = File.read(Dir[File.join(dir, "db/migrate/*_create_widgets.rb")].first)

      assert_match(/create_table :widgets, id: :uuid do/, migration)
      assert_match(/t\.references :post, null: false, foreign_key: true, type: :uuid/, migration)
    end
  end
end
