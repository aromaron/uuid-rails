require_relative "lib/uuid/version"

Gem::Specification.new do |spec|
  spec.name = "uuid-rails"
  spec.version = Uuid::VERSION
  spec.authors = [ "aromaron" ]
  spec.summary = "UUIDv7 primary keys for SQLite Rails apps, stored as blob(16) and shown as base36"
  spec.homepage = "https://github.com/aromaron/uuid-rails"
  # MIT for our own code; the parts adapted from Fizzy keep its O'Saasy licence (LICENSE.md).
  spec.licenses = [ "MIT", "Nonstandard" ]
  spec.metadata["allowed_push_host"] = "none"
  spec.required_ruby_version = ">= 3.3"

  spec.files = Dir["lib/**/*", "LICENSE.md", "README.md"]

  # The id default hooks a Rails internal (apply_pending_attribute_modifications),
  # so the gem allows only the Rails versions it is tested on.
  spec.add_dependency "activerecord", ">= 8.1.4", "< 8.2"
  spec.add_dependency "railties", ">= 8.1.4", "< 8.2"
  spec.add_dependency "sqlite3", ">= 2.1"
end
