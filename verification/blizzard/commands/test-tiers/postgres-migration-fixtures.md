# `blizzard:postgres-migration-fixtures` detail

<!-- rumdl-disable MD001 -->

The migration-fixtures proof spoke of [`../test-tiers.md`](../test-tiers.md). Read
[`../../../blizzard.md`](../../../blizzard.md) first for the command inventory.

### blizzard:postgres-migration-fixtures

`mise run postgres-migration-fixtures` runs every case that takes its store from the backend-selecting fixtures, their
own component proofs among them, once on SQLite and once on Postgres, under `-n auto`, with retired revisions included.
It selects them by the `store_backends` marker collection puts on each. `BLIZZARD_TEST_POSTGRES_URL` names a disposable
Postgres server whose role may create and drop databases; `blizzard/docs/ci.md` carries the commands that start and
remove one. Missing prerequisites end the session with a usage error, never a skip.

It asserts that each case holds a database of its own, revision stamp included, that a store stands at the revision the
case asked for, and that a case that raises still has its database dropped.

Hand-run: no workflow runs it, and no pull request is gated on it. The fixtures' SQLite path runs in the default suite;
their Postgres path runs only here. A migration test that takes its store another way is not reached.
