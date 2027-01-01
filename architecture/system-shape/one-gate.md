# One gate per tenant route

This spoke owns how a hub tenant route decides whether its caller may act, and how what they did is recorded; the
macro-shape hub is [../system-shape.md](../system-shape.md). Who holds which verbs where — roles, grants, reach — is the
domain model's ([../../domain/tenancy.md](../../domain/tenancy.md)). Every rule here follows the slot skeleton owned by
`winter-canon:/rule-shape.md` (`canon:rule-shape`).

## Every tenant route declares exactly one gate (`bzh:one-gate`)

**Rule.** Every person-facing tenant route declares exactly one `gate(verb, at=...)` or `member()` from
`hub/api/access.py`, naming the verb its act needs and the area it falls in: the tenant (the default), a `{project}`
path (`project_path`), the record its path names (an `of_*` locator in `hub/api/locators.py`), or a deferred area the
route locates itself — `anywhere` for a listing or stream, `in_body` for ingest and creation, `each_of(of_*)` for a body
naming several records, `the_calls_project` for the one project the caller sees, `of_flow` for a flow's linking
projects. `Access` is the only code that compares a verb with a reach, but for the rules of granting in
`hub/auth/grants.py`, which weigh the actor's reach against another holder's or a role's inside the identity unit and
which a route answers through `Access.lacking`; a second verb an act needs beside its gate — a cadence whose chore
promotes its chunk, an urgency retire that moves chunks, a dependency's prerequisite, each change of an applied
configuration document (`bzh:config-apply`) — is asked of the same `Access`. A route only a credential itself may use
declares `key_itself()` or `sentinel_itself()` instead. `sentinel_itself(else_=verb)` also admits whoever holds the verb
in some area, and the route narrows what each may read. Runner, host and hub-level gates (`require_runner_principal`,
`require_host_principal`, `require_hub`) stay outside it.

**Why.** One place judges in one order: a verb held in no area is refused `403` before anything is read; the record or
project is then located, and one in a project the caller does not reach answers exactly as a missing one, so a refusal
never confirms a hidden record exists; only then is the verb compared in that area, and its `403` names the verb and the
area. A route that checked its own permission could skip a step or reorder them.

**Scope.** A locator answers `Missing` for a record that does not exist, so a missing and a hidden record take one path
and one `404` body, identical to the route's; it answers `None` only where the route refuses an absence itself, and
otherwise the record's project with that `404` body. A listing at `anywhere` narrows its rows to `Access.where(verb)`. A
batch asks `Access.require_each` before it changes anything, so one record the caller cannot see changes none. A
deprecated route takes its replacement's gate. A route that hides a record or refuses a verb with an answer of its own
raises it through `Access.refusing`, so the request's span records the refusal. A view that keeps to narrowed reads
finds a hidden record and a missing one alike, so it asks the narrowed port's `hides(value)`, which reads the tenant's
records and answers only yes or no, before it raises.

**Detect.** The census in `tests/unit/hub/api/test_route_classification.py` (`blizzard:unit-test-scoped`) fails a tenant
route declaring no gate, two, or a verb other than its classification in `tests/support/route_classes.py`. By eye: a
route reading `identity.permissions` or `reach` itself; a locator whose missing-record body differs from the route's; a
route raising after `Access.sees` or `Access.allows` answers no without `Access.refusing`.

**Do.** `identity: Annotated[ResolvedIdentity, Depends(gate(Permission.CHUNK_CONTROL, at=of_chunk))]`, then
`access.require_located(Permission.FLEET_VIEW, chunk_located(records, prerequisite_id))` for the second verb.

**Don't.** A route comparing `Permission.CHUNK_CONTROL in identity.permissions` and raising its own `403` — it skips the
hidden-record `404` and names no area.

**See also.** `bzh:held-work-covers` ([./held-work.md](./held-work.md)) — the second check a write that steers work
owes; `bzh:mint-names-person` ([./work-and-its-person.md](./work-and-its-person.md)) — who a chunk or cadence the route
creates answers to.

## A gated route that changes something records its act (`bzh:gated-change-records-act`)

**Rule.** Behind every tenant route under a `gate(...)` or `member()` that changes something, the domain service takes
the caller's `Principal` and records what they did in the transaction that makes the change: through
`IWriteActRepository.record`, or `IdentityWrites.record_act` in an identity unit. A configured record's act is derived
from its change row by `ConfigActs`, so the two name one record at one instant. The act names the record as it is called
after the change. A subject label can be a proposal title, finding summary or invitation address. Keep payloads, secret
values and tokens out of the act. A request that changes nothing records none, except a sweep request. See
[sweeps and multi-segment re-derives](../crash-correctness/hub.md#a-persons-change-and-its-act) for their transaction
boundaries.

**Why.** An act is the only answer to who changed a record, and nothing can rebuild one that was never written. Recorded
at the edge or in a transaction of its own, it would name changes that never landed and miss ones that did.

**Scope.** Every tenant route a person's session reaches, with no exemption. A runner's or host's own lane, a cadence's
mint and an import record none, and nor does a person's session on a hub-level route, except the graph sync, whose mints
are acts in each tenant they land in. An agent on a hub-level route does record one, in the tenant that issued its
access, except that deleting a tenant keeps the agent on the deletion itself. What counts as an act is the domain
model's ([../../domain/operations.md](../../domain/operations.md#who-did-what)).

**Detect.** The census in `tests/unit/hub/api/test_act_census.py` (`blizzard:unit-test-scoped`) walks each gated route's
code, whatever its method. It counts `IWrite…` and `…Writer` ports, repository saves, direct `connection_for` calls and
store writes. A route that reaches a write and no act fails. Reading a recorder without calling it earns no credit. The
walk follows callbacks when the callee calls the parameter. It takes every branch, so a call on one path can mask a
missing act on another. It can miss writes through `getattr`, unannotated parameters, callbacks held in fields or ports
outside those conventions. Check those paths by eye, along with a service that returns before it records, a repeat that
records again, an act recorded outside the change's transaction, or a subject that exposes a payload or secret.

**Do.** `self._acts.record(act_by(by, "host.move", Permission.RUNNER_ADD, subject, ...), transaction=unit)` in the unit
that saved the order, after the check that the order moved.

**Don't.** Pass `identity.user_id` to a service that writes: the act could name neither how the caller came nor the
identity they came as.

**See also.** `bzh:caller-kind-on-acts` below — how an act says how its caller came; `bzh:actors-by-user-id`
([./store-facts.md](./store-facts.md)) — what an actor column holds;
[../crash-correctness/hub.md](../crash-correctness/hub.md) — the transaction a change and its act share.

## A new kind of caller gets its own kind on acts (`bzh:caller-kind-on-acts`)

**Rule.** Give a new way to reach the hub — anything that acts and is not a signed-in person — its own caller type, its
own `ViaKind`, its own branch in `act_by`, and an actor selector on the events feed, in the change that admits it.

**Why.** An act is how an operator tells what software did from what a person did. A caller resolved as a session blames
the person, and `Principal.access_key()` takes any `Via` it does not exclude for an access key.

**Scope.** A caller that acts for a person is a `Principal` with its own `Via` member. One that can act with no person
named cannot be a `Principal`, which needs a user id, so it is its own member of `Actor`, as `RunnerActor` is. A new act
by an existing caller needs none of this: it passes the caller's `Principal` to `act_by`
(`bzh:gated-change-records-act`). An access key keeps its own kind whoever holds it. A runner needs no selector: the
operational log already filters by runner.

**Detect.** A member added to `Via` in `src/winter_fleet/hub/auth/reach.py` that `Principal.access_key()` does not
exclude; a member added there or to `Actor` that has no `ViaKind` or no `act_by` branch in
`src/winter_fleet/hub/domain/accountability/model.py`; a new credential resolved to `via=Session()`; a kind other than a
session's or a runner's absent from `_ACTOR_KINDS` in `src/winter_fleet/hub/api/events.py`; an `Act` built with a
literal `via`.

**Do.** `Agent` in `Via`, `ViaKind.AGENT`, the `isinstance(actor.via, Agent)` branch that records the chunk and node,
and the `agents` selector.

**Don't.** Resolve a new assistant's token to a `Principal` with `via=Session()` because it acts for a person — every
act it makes then reads as theirs.

## Known debt

- **Access keys have no actor selector** (`bzh:caller-kind-on-acts`). `_ACTOR_KINDS` in
  `src/winter_fleet/hub/api/events.py` accepts `agents` and `identity:<id>` only, so an act done with a key is recorded
  under `ViaKind.KEY` but the events feed cannot be narrowed to that key.
- **Sentinels have no actor selector** (`bzh:caller-kind-on-acts`). The same `_ACTOR_KINDS` has no `sentinel:<id>`, and
  `GET /api/events/actors` lists no sentinel, so an act recorded under `ViaKind.SENTINEL` is found by its identity
  alone.
