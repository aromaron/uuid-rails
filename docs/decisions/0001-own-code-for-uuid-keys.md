# 0001. Our own code for UUIDv7 keys on SQLite

Date: 2026-12-17

## Status

Accepted.

## Context

The fleet takes what Rails ships first, then an existing gem as it is
(HSE-1), and writes its own code only when neither does the job. KEY-1 asks
for UUIDv7 primary keys stored as `blob(16)` and shown as 25-character base36,
with binary foreign keys, a schema dumper, reference defaults and
deterministic fixture ids.

Rails 8.1 has no UUID type for SQLite. On 17 December 2026 no published gem
did what KEY-1 asks:

- `uuid_v7` 0.1.6.1 stores `BINARY(16)` but shows canonical dashed UUIDs, not
  base36. It needs `attribute :x_id, :uuid_v7` on every foreign key and has no
  schema dumper, no reference default and no fixture ids. Its last release was
  in March 2025.
- `rails-uuid-pk` 0.13.0 and `sqlite_crypto` 2.3.0 store UUIDs on SQLite as
  36-character strings.

## Decision

Write our own gem. The closest gem lacks four of the seven pieces, and its id
format is the wrong one, so neither a fork nor a pull request upstream would
get there. The gem packages the pattern Fizzy and gruvex already run.

Fixture ids use our own generator:

- Rails was checked first: its `FixtureSet.identify(label, :uuid)` gives a
  UUIDv5, which is not time-ordered, so fixtures would not sort before the
  records a test creates.
- Fizzy's generator does the same as ours, but with float math; ours is exact
  integer math with less code.

Fizzy's `_uuid` label suffix is kept; its branch that also gave `:string`
columns uuid ids is not (KEY-4).

## Consequences

- We maintain the type, the schema dumper and the fixture ids ourselves,
  including the hook on a Rails internal for the id default.
- Fixture ids must not change between versions, since apps' fixtures and
  tests rely on them.
- The parts adapted from Fizzy keep their O'Saasy notice in `LICENSE.md`.
