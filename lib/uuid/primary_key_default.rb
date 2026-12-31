module Uuid
  # Gives uuid primary keys a generated default, so `new` records already have
  # an id, Active Storage and Action Text included. Rails applies attribute
  # declarations here each time it builds a model's default attributes from its
  # table. This is a Rails internal: the gemspec allows only tested versions,
  # and test/primary_key_default_test.rb fails if the hook stops running.
  # After basecamp/fizzy's UuidPrimaryKeyDefault (see LICENSE.md).
  module PrimaryKeyDefault
    def apply_pending_attribute_modifications(attributes)
      super.tap do
        key = table_name && primary_key
        if key.is_a?(String) && attributes[key]&.type.is_a?(ActiveRecord::Type::Uuid)
          attributes[key] = attributes[key].with_user_default(-> { ActiveRecord::Type::Uuid.generate })
        end
      end
    end
  end
end
