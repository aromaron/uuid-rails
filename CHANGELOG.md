# Changelog

All notable changes to this project are recorded here. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and the project uses
[Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.2.0] - 2026-12-31

### Added

- PostgreSQL 18 support: native `uuid` columns shown as base36, `uuidv7()` as the
  default of uuid primary keys, `type: :uuid` as the default for references, and
  arrays of uuids.

### Changed

- The gem no longer depends on `sqlite3`. An app that relied on it to install
  `sqlite3` must name it in its own Gemfile. Nothing else changes on SQLite.

## [0.1.1] - 2026-12-19

### Changed

- Our own code is released under the MIT licence. The parts adapted from
  Fizzy keep their O'Saasy notice in `LICENSE.md`, and the gemspec lists both
  licences.
- The reasons for writing the gem and its fixture id generator moved from the
  README to `docs/decisions/0001-own-code-for-uuid-keys.md`. No code changes.

## [0.1.0] - 2026-12-17

### Added

- `ActiveRecord::Type::Uuid`: UUIDv7 ids stored as `blob(16)` and shown as
  25-character base36. It accepts base36 and canonical UUID strings, and
  anything else casts to nil.
- New ids from `SecureRandom.uuid_v7(extra_timestamp_bits: 12)`, set as the
  primary key's attribute default.
- On SQLite: `blob(16)` columns read as `:uuid`, `t.uuid` and `id: :uuid`,
  a schema dumper for them, and `type: :uuid` as the default for
  `t.references`, `t.belongs_to` and `add_reference`.
- `primary_key_type: :uuid` for generators.
- Deterministic UUIDv7 fixture ids from labels, which sort before records a
  test creates.

[Unreleased]: https://github.com/aromaron/uuid-rails/compare/v0.2.0...HEAD
[0.2.0]: https://github.com/aromaron/uuid-rails/compare/v0.1.1...v0.2.0
[0.1.1]: https://github.com/aromaron/uuid-rails/compare/v0.1.0...v0.1.1
[0.1.0]: https://github.com/aromaron/uuid-rails/releases/tag/v0.1.0
