# 0002. Native uuid columns on PostgreSQL

Date: 2026-12-31

## Status

Accepted.

## Context

PostgreSQL has a 16-byte `uuid` type and Rails already creates, reads and dumps
it. Two things differ from what this gem gives on SQLite: Rails shows the ids as
dashed strings, and its default for a uuid primary key is `gen_random_uuid()`, a
version 4 id that does not sort by creation time.

## Decision

- Keep the native `uuid` column. A subclass of the type sends the dashed string
  and returns base36, so ids look the same in Ruby on both databases.
- Primary keys default to `uuidv7()`, PostgreSQL's own function. Active Record
  still sets the id on `new`; the default covers rows inserted without it.
- `uuidv7()` came with PostgreSQL 18, so that is the oldest version supported. An
  older server fails when it creates the first table, not later.
- The gem no longer depends on `sqlite3`. An app names its own database gem.

A `bytea` column, to share the SQLite code, was rejected: it takes more space
than `uuid` and other tools can't read it as an id.

## Consequences

- SQL outside Active Record sees dashed ids. A base36 id in a raw SQL string must
  be converted first, or PostgreSQL rejects it.
- The tests run on both databases, so working on the gem needs PostgreSQL 18.
