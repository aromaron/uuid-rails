ENV["RAILS_ENV"] = "test"
require_relative "dummy/config/environment"
# Before test_help, which connects.
ActiveRecord::Tasks::DatabaseTasks.create_current("test") if ENV["DB"] == "postgresql"
require "rails/test_help"

ActiveRecord::Schema.verbose = false
load Rails.root.join("db/schema.rb")

class ActiveSupport::TestCase
  self.fixture_paths = [ File.expand_path("fixtures", __dir__) ]
  fixtures :all

  def postgresql? = ActiveRecord::Base.connection_db_config.adapter == "postgresql"
end
