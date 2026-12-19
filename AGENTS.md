# uuid-rails

The fleet's shared UUIDv7 keys gem (roadmap task T2, decision D1).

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
