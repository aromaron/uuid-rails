ENV["RAILS_ENV"] = "test"
require_relative "dummy/config/environment"
require "rails/test_help"

ActiveRecord::Schema.verbose = false
load Rails.root.join("db/schema.rb")

class ActiveSupport::TestCase
  self.fixture_paths = [ File.expand_path("fixtures", __dir__) ]
  fixtures :all
end
