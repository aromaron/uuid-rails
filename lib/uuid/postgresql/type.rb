require "active_record/type/uuid"

module Uuid
  module Postgresql
    # The same base36 ids in Ruby, sent to a native uuid column as the
    # canonical dashed string PostgreSQL reads and returns.
    class Type < ActiveRecord::Type::Uuid
      def binary?
        false
      end

      def serialize(value)
        if (base36 = cast(value))
          self.class.base36_to_hex(base36).unpack("a8a4a4a4a12").join("-")
        end
      end

      def deserialize(value)
        if value
          self.class.hex_to_base36(value.delete("-"))
        end
      end
    end
  end
end
