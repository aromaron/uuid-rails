module Uuid
  # Fixtures get deterministic UUIDv7 ids derived from their labels. The
  # timestamp is 2024-01-01 plus the CRC32 Rails uses for integer fixture ids,
  # in milliseconds, so fixtures sort like integer fixtures and records created
  # by tests sort after them. Integer arithmetic keeps it exact.
  #
  # A label ending in `_uuid` asks for the uuid form regardless of column type,
  # for ERB in fixtures: <%= ActiveRecord::FixtureSet.identify("acme_uuid") %>.
  # The suffix is after basecamp/fizzy (see LICENSE.md).
  module FixtureSet
    EPOCH = Time.utc(2024, 1, 1)

    def identify(label, column_type = :integer)
      if label.to_s.end_with?("_uuid")
        uuid_v7_for(label.to_s.delete_suffix("_uuid"))
      elsif column_type == :uuid
        uuid_v7_for(label.to_s)
      else
        super
      end
    end

    private
      def uuid_v7_for(label)
        time_ms = EPOCH.to_i * 1000 + Zlib.crc32("fixtures/#{label}") % (2**30 - 1)
        random = Digest::SHA256.hexdigest(label)

        hex = format("%012x", time_ms) +
          "7" + random[0, 3] +
          (0x8 | (random[3].hex & 0x3)).to_s(16) + random[4, 15]

        ActiveRecord::Type::Uuid.hex_to_base36(hex)
      end
  end
end
