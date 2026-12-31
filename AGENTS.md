# uuid-rails

UUIDv7 primary keys for Rails apps. The README says what it does; this file is
for working on the gem itself.

- The gem knows nothing about the apps that use it: never name one, or an app's
  own rules, in code, comments, docs, commits or PRs.
- SQLite only for now. Database-specific code lives only in
  `lib/uuid/<adapter>/` and its Railtie hook; keep everything else neutral so a
  later version can add adapters (see README, "Databases").
- Run `bin/ci` before opening a PR and before merging.
- The reasons behind choices go in `docs/decisions/`, one record each;
  releases go in `CHANGELOG.md` (Keep a Changelog).
- Bump the Rails range in the gemspec only after `bin/ci` passes on that
  version; the id default hooks a Rails internal.
- Fixture ids must not change between versions: apps' fixtures and tests rely
  on them. `test/fixture_set_test.rb` pins a known id.
- Code taken from Fizzy keeps its O'Saasy notice in `LICENSE.md`.
