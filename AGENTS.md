# uuid-rails

UUIDv7 primary keys for Rails apps. The README says what it does; this file is
for working on the gem itself.

- The gem knows nothing about the apps that use it: never name one, or an app's
  own rules, in code, comments, docs, commits or PRs.
- SQLite and PostgreSQL. Database-specific code lives only in
  `lib/uuid/<adapter>/` and its Railtie hook; everything else stays neutral
  (see README, "Databases").
- `bin/ci` runs the tests on both databases and needs PostgreSQL 18. Run it before opening a PR and before merging.
- The reasons behind choices go in `docs/decisions/`, one record each;
  releases go in `CHANGELOG.md` (Keep a Changelog).
- Bump the Rails range in the gemspec only after `bin/ci` passes on that
  version; the id default hooks a Rails internal.
- Fixture ids must not change between versions: apps' fixtures and tests rely
  on them. `test/fixture_set_test.rb` pins a known id.
- Code taken from Fizzy keeps its O'Saasy notice in `LICENSE.md`.
