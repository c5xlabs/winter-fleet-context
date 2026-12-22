# `blizzard:winter-binding` detail (`bzh:matrix-tier-winter-binding`)

<!-- the `###` section below is machine-parsed by `blizzard-context:/scripts/check-registry-drift.py`'s `_sections(text, "###")` — at `##` it reads no sections at all. -->
<!-- rumdl-disable MD001 -->
<!-- The `###` heading, every test-filename code span, and each `mise run` name with its paired command span are machine-checked registrations — keep them verbatim, inside the section. -->

The winter-binding spoke of the test-tier hub [`../test-tiers.md`](../test-tiers.md). Read
[`../../../blizzard.md`](../../../blizzard.md) first for the short command and the method-id inventory;
[`../../commands.md`](../../commands.md) routes to the other methods' detail.

### blizzard:winter-binding

The tier command is `BLIZZARD_WINTER_BINDING=1 uv run pytest -m winter_binding tests/winter/`
(`mise run winter-binding`) — the `winter` and `winter-workspace` providers, each driven against its real CLI: Python
and Rust. It runs locally and nowhere else, and no CI workflow checks out a winter source. The platform tiers
(`blizzard:service-test`, `blizzard:crash-sweep`) run on the built-in `basic` provider over a winter-free fixture, so
this tier is the only place the bindings are proven.

It needs the sibling provisioned `blizzard-mock` worktree and, for each provider, its CLI, discovered only in
`tests/winter/support.py`:

- `winter` — a checkout that commits the Python CLI: `$BLIZZARD_MOCK_WINTER_SOURCE`, else the walk up from the blizzard
  root. The walk accepts any workspace with a `tools/winter-cli` directory, whatever it holds. In a workspace on the
  Rust CLI, delete a leftover one or set the variable; otherwise these cases fail in setup instead of skipping.
- `winter-workspace` — an installed workspace version: `$BLIZZARD_MOCK_WORKSPACE_VERSION`, else the one `winter current`
  selects in the blizzard root.

Unset `BLIZZARD_WINTER_BINDING` skips every case with a reason naming it. Set, a provider whose CLI is not found skips
its cases, naming the variable that points at one: read the skips before calling both providers proven. A CLI that is
found but cannot set the workspace up fails them.

- `tests/winter/test_winter_provider_real_cli.py` — acquire returns a clean worktree and resets the previous tenant's
  dirt, and a re-acquire recovers stale feature-branch tracking and discards unpublished work, over a real workspace. A
  service configuration the Rust CLI refuses fails the acquire.
- `tests/winter/test_winter_cross_project_reuse.py` — one environment passed between chunks of two projects starts each
  on its own target branch.
- `tests/winter/test_winter_chunk_lands.py` — one chunk built, reviewed, and delivered to bare `main` over each
  provider, the winter twin of the [basic workspace delivery service test](./service.md#blizzardservice-test).

The provider's allocation logic against fake winter and git seams stays at the unit tier.
