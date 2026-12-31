# uuid-rails

UUIDv7 primary keys for Rails apps on SQLite and PostgreSQL: 16 bytes in the
database, 25-character base36 in Ruby, URLs and params. Tested on Rails 8.1.

## Databases

| | Column | Primary key default in the database |
| --- | --- | --- |
| SQLite | `blob(16)` | none |
| PostgreSQL 18 or later | `uuid` | `uuidv7()` |

Add the database's own gem (`sqlite3` or `pg`) to the app's Gemfile; this gem
depends on neither.

- `lib/active_record/type/uuid.rb`, `lib/uuid/primary_key_default.rb`,
  `lib/uuid/fixture_set.rb` and the generator setting are shared.
- `lib/uuid/sqlite/` and `lib/uuid/postgresql/` hold what is specific to each.
  The Railtie wires them up in the adapter's load hook.

A MySQL adapter would map `binary(16)` the way SQLite does (Fizzy has it).

## Install

```ruby
gem "uuid-rails", git: "git@github.com:aromaron/uuid-rails.git", tag: "v0.2.0"
```

The Railtie does the rest. No initializer is needed.

## What it does

- `ActiveRecord::Type::Uuid`: 16 bytes in the database, base36 in Ruby. Accepts
  base36 and canonical UUID strings (`0190a5b2-7c3e-…`). Anything else casts to
  nil, so `find` with a malformed id raises `RecordNotFound`.
- New ids come from `SecureRandom.uuid_v7(extra_timestamp_bits: 12)`, so they
  sort in creation order even within one millisecond.
- A uuid primary key gets the generated id as an attribute default, so
  `Model.new.id` is already set. Active Storage and Action Text records are
  covered with no extra code.
- `t.uuid` and `id: :uuid` create the columns, `schema.rb` dumps them back, and
  `t.references`, `t.belongs_to` and `add_reference` default to `type: :uuid`.
  Pass `type: :integer` (or `:bigint`) to opt out.
- On PostgreSQL, arrays of uuids are base36 too, and a row inserted without Active
  Record gets a UUIDv7 from the database. Raw SQL sees dashed ids:
  `where(id: id)` converts them, `where("id = ?", id)` does not.
- Generators get `primary_key_type: :uuid`, so `bin/rails g model` writes
  `id: :uuid`.
- Fixtures get deterministic UUIDv7 ids from their labels. They sort like
  Rails' integer fixture ids, and before any record a test creates. In ERB,
  `ActiveRecord::FixtureSet.identify("acme_uuid")` gives the uuid form for any
  column.

Tables that a third-party gem creates with integer keys keep them.

## Rails versions

The attribute default hooks `apply_pending_attribute_modifications`, a Rails
internal. The gemspec allows only the Rails versions the tests run on
(`>= 8.1.4, < 8.2`), and `test/primary_key_default_test.rb` fails if the hook
stops running. Widen the range only after the tests pass on the new version.

## Development

`bin/ci` runs rubocop, then the tests against the dummy app in `test/dummy`, once
on each database. It needs PostgreSQL 18 on `127.0.0.1` with a `postgres` user, or
`PGHOST` and `PGUSER`, and creates the `uuid_rails_test` database. For one
database: `DB=sqlite3 bundle exec rake test` or `DB=postgresql …`.
The reasons behind the gem's choices are in `docs/decisions/`, and its
releases in `CHANGELOG.md`.

MIT licence, except the parts adapted from basecamp/fizzy, which keep Fizzy's
O'Saasy licence; see `LICENSE.md`.
