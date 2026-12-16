# `blizzard:postgres-runner-uow-concurrency` detail

<!-- rumdl-disable MD001 -->

The runner store's Postgres concurrency proof spoke of [`../test-tiers.md`](../test-tiers.md). Read
[`../../../blizzard.md`](../../../blizzard.md) first for the command inventory.

### blizzard:postgres-runner-uow-concurrency

`uv run --extra postgres python scripts/check_runner_uow_postgres.py` includes the optional Postgres driver and requires
`BLIZZARD_UOW_POSTGRES_URL` naming a Postgres server whose user may create and drop databases. Each case creates a
uniquely named database through `tests/support/migrations/store_backends.py`, migrates a runner store to head in it, and
force-drops it; do not point it at a server on which that privilege is inappropriate. Missing prerequisites fail, never
skip.

Units open through the production openers and write through production store methods, one connection per thread. Each
case reports `PASS` or `FAIL` and any failure fails the run:

- **Exclusion**: the second writer is observed blocked by the first's backend on a lease lock, the hosting lock, a
  runner key with no row yet, the first host settings write, and an empty host record kind. Units locking different
  runners run together, and overlapping lock sets named in different orders both commit without deadlock.
- **Decided under the lock**: two settings writes at one revision leave one commit, one conflict, and one history row; a
  raise after the history append rolls back entries, revision and history; two creates of one host record key leave one
  record.
- **Declaration against capture**, in both orders: the attachment is refused behind the judgement capture's unit, or the
  capture reads it.
- **Lease-locked admission**: an ask is refused behind the attempt close's unit, or records ahead of it; a forced
  takeover is refused behind the judgement capture's buffered completion, or the capture lands behind its fence; and the
  drain's shell-mint disposition waits behind a unit holding the lease.
- **First inserts**: every writer misses the row before any inserts it, for a graph artifact, a lease token and a
  workspace prompt, and for eight writers allocating from a new outbox lane's counter or a new runner's fact counter.

Database lock and statement timeouts and a process deadline make stalled writers fail. It cannot see a multi-row outbox
allocation, the settings apply path, or migration history; the migration only builds the schema.

Run by hand as above, and nightly and on demand by `.github/workflows/postgres-uow-concurrency.yml`, beside the hub
proof and against the same `postgres:16` service; it never runs on a pull request or a `master` push.
