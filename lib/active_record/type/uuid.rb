require "active_record"
require "securerandom"

module ActiveRecord
  module Type
    # UUIDv7 ids stored as 16-byte blobs and held in Ruby as 25-character
    # base36 strings, which is also how they appear in URLs and params.
    # Database-neutral: each adapter under lib/uuid/ registers it and maps its
    # 16-byte column type to it. After basecamp/fizzy (see LICENSE.md), with gruvex's additions.
    class Uuid < Binary
      BASE36_LENGTH = 25 # 36^25 > 2^128
      BASE36_FORMAT = /\A[0-9a-z]{25}\z/
      CANONICAL_FORMAT = /\A\h{8}-\h{4}-\h{4}-\h{4}-\h{12}\z/
      MAX = 2**128 - 1

      class << self
        def generate
          # Sub-millisecond timestamp bits keep ids in creation order within a millisecond.
          hex_to_base36 SecureRandom.uuid_v7(extra_timestamp_bits: 12).delete("-")
        end

        def hex_to_base36(hex)
          hex.to_i(16).to_s(36).rjust(BASE36_LENGTH, "0")
        end

        def base36_to_hex(base36)
          base36.to_s.to_i(36).to_s(16).rjust(32, "0")
        end
      end

      def type
        :uuid
      end

      # Base36 ids pass through, canonical UUID strings become base36, and
      # anything else is nil, so a malformed id in `find` matches no record.
      def cast(value)
        return unless value.is_a?(::String)

        case value
        when CANONICAL_FORMAT
          Uuid.hex_to_base36(value.delete("-"))
        when BASE36_FORMAT
          value if value.to_i(36) <= MAX
        end
      end

      def serialize(value)
        if (base36 = cast(value))
          super [ Uuid.base36_to_hex(base36) ].pack("H*")
        end
      end

      def deserialize(value)
        if value
          Uuid.hex_to_base36(value.to_s.unpack1("H*"))
        end
      end
    end
  end
end
