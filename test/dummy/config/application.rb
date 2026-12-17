require "rails"
require "active_record/railtie"
require "active_storage/engine"
require "action_text/engine"
require "uuid-rails"

module Dummy
  class Application < Rails::Application
    config.load_defaults 8.1
    config.root = File.expand_path("..", __dir__)
    config.eager_load = false
    config.logger = Logger.new(nil)
    config.active_storage.service = :test
    config.active_support.deprecation = :raise
  end
end
