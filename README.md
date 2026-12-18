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
gem "uuid-rails", git: "git@github.com:aromaron/uuid-rails.git", tag: "v0.1.0"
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

## Why our own code

The fleet takes what Rails ships first, then an existing gem as it is (HSE-1).
Rails 8.1 has no UUID type for SQLite, and on 17 December 2026 no published gem
did what KEY-1 asks:

- `uuid_v7` 0.1.6.1 stores `BINARY(16)` but shows canonical dashed UUIDs, not
  base36. It needs `attribute :x_id, :uuid_v7` on every foreign key and has no
  schema dumper, no reference default and no fixture ids. Its last release was
  in March 2025.
- `rails-uuid-pk` 0.13.0 and `sqlite_crypto` 2.3.0 store UUIDs on SQLite as
  36-character strings.

The closest gem lacks four of the seven pieces, and its id format is the wrong
one, so neither a fork nor a pull request upstream would get there. This gem
packages the pattern Fizzy and gruvex already run.

Fixture ids use our own generator, for two reasons:

- Rails was checked first: its `FixtureSet.identify(label, :uuid)` gives a
  UUIDv5, which is not time-ordered, so fixtures would not sort before the
  records a test creates.
- Fizzy's generator does the same as ours, but with float math; ours is exact
  integer math with less code.

Fizzy's `_uuid` label suffix is kept; its branch that also gave `:string` columns uuid ids is not (KEY-4).

## Rails versions

The attribute default hooks `apply_pending_attribute_modifications`, a Rails
internal. The gemspec allows only the Rails versions the tests run on
(`>= 8.1.4, < 8.2`), and `test/primary_key_default_test.rb` fails if the hook
stops running. Widen the range only after the tests pass on the new version.

## Development

`bin/ci` runs rubocop and the tests against the dummy app in `test/dummy`.

MIT licence, except the parts adapted from basecamp/fizzy, which keep Fizzy's
O'Saasy licence; see `LICENSE.md`.
