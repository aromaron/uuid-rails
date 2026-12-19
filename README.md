# uuid-rails

UUIDv7 primary keys for SQLite Rails apps, as the fleet standard requires
(KEY-1 to KEY-4): stored as `blob(16)`, shown as 25-character base36 in Ruby,
URLs and params. Tested on Rails 8.1.

## Databases

v0.1 supports SQLite only, the fleet's database (STK-1). The code is laid out
so others can be added without renaming the gem or moving what apps use:

- `lib/active_record/type/uuid.rb`, `lib/uuid/primary_key_default.rb`,
  `lib/uuid/fixture_set.rb` and the generator setting are database-neutral.
- `lib/uuid/sqlite/` holds what is SQLite-specific: the `blob(16)` mapping, the
  schema dumper and the reference default. The Railtie wires it up, and
  registers the type, in the `:active_record_sqlite3adapter` load hook.

A MySQL adapter would map `binary(16)` the same way (Fizzy has it). PostgreSQL
would need to override Rails' native `uuid` type, which Rails reads as a dashed
string.

## Install

```ruby
gem "uuid-rails", git: "git@github.com:aromaron/uuid-rails.git", tag: "v0.1.1"
```

The Railtie does the rest. No initializer is needed.

## What it does

- `ActiveRecord::Type::Uuid`: binary in the database, base36 in Ruby. Accepts
  base36 and canonical UUID strings (`0190a5b2-7c3e-…`). Anything else casts to
  nil, so `find` with a malformed id raises `RecordNotFound`.
- New ids come from `SecureRandom.uuid_v7(extra_timestamp_bits: 12)`, so they
  sort in creation order even within one millisecond.
- A uuid primary key gets the generated id as an attribute default, so
  `Model.new.id` is already set. Active Storage and Action Text records are
  covered with no extra code.
- On SQLite, `blob(16)` columns read as `:uuid`. `t.uuid` and `id: :uuid` create
  them, `schema.rb` dumps them back, and `t.references`, `t.belongs_to` and
  `add_reference` default to `type: :uuid`. Pass `type: :integer` to opt out.
- Generators get `primary_key_type: :uuid`, so `bin/rails g model` writes
  `id: :uuid`.
- Fixtures get deterministic UUIDv7 ids from their labels. They sort like
  Rails' integer fixture ids, and before any record a test creates. In ERB,
  `ActiveRecord::FixtureSet.identify("acme_uuid")` gives the uuid form for any
  column.

Tables that a third-party gem creates with integer keys keep them (KEY-4).

## Rails versions

The attribute default hooks `apply_pending_attribute_modifications`, a Rails
internal. The gemspec allows only the Rails versions the tests run on
(`>= 8.1.4, < 8.2`), and `test/primary_key_default_test.rb` fails if the hook
stops running. Widen the range only after the tests pass on the new version.

## Development

`bin/ci` runs rubocop and the tests against the dummy app in `test/dummy`.
The reasons behind the gem's choices are in `docs/decisions/`, and its
releases in `CHANGELOG.md`.

MIT licence, except the parts adapted from basecamp/fizzy, which keep Fizzy's
O'Saasy licence; see `LICENSE.md`.
