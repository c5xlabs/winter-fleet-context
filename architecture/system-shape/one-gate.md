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
configuration document (`bzh:config-apply`) — is asked of the same `Access`. Runner, host and hub-level gates
(`require_runner_principal`, `require_host_principal`, `require_hub`) stay outside it.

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

**Scope.** Every tenant route a person's session reaches, with no exemption. A person's session on a hub-level route, a
runner's or host's own lane, a cadence's mint and an import record none. An agent on a hub-level route does record one,
in the tenant that issued its access, except that deleting a tenant keeps the agent on the deletion itself. What counts
as an act is the domain model's ([../../domain/operations.md](../../domain/operations.md#who-did-what)).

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

## Steering work that holds access takes that access (`bzh:held-work-covers`)

**Rule.** Give every new way to change what a promoted chunk, a cadence or a graph does the held check beside its gate,
so the caller must cover the grant the affected work runs with as that grant stands now. Ask it before the write and
again under the write's lock. Which changes count is the domain model's
([../../domain/work/accountability.md](../../domain/work/accountability.md#who-can-steer-the-work)).

**Why.** Whoever sets an agent's instructions spends its access, so a path that skips the check lends that access to
anyone holding the gate's verb. A check made only before the write misses a grant or a run-as choice that changes while
the request waits for the lock.

**Scope.** Covers a path that reaches the change indirectly: a configuration document, a routine or scope a cadence
uses, a tenant default, a hub-wide sync, and a runner forwarding a person's note. A change that only stops, holds or
releases work takes its gate alone. A handover asks the same of the grant the work would have under its taker.

**Detect.** No census finds a missing check. For each new or changed write to a chunk, cadence, routine, scope, graph or
tenant default, ask: *could this change what an agent-operator is told, which steps it runs, or what it runs as?* If so,
look for `RequestHeld` or `RequestHeldGraphs` on the route, a call before the write, and a `check` passed into the
service's transaction. A `covers` comparison written in a route is a breach too: `hub/auth/held.py` owns it.

**Do.** `held.chunk(chunk, to_graph)` before the restart, then `check=partial(held.locked_chunk, to_graph)` into the
service that restarts it. A graph write passes `check=held.check`.

**Don't.** A new `POST /chunks/{id}/instructions` gated on `chunk:control` alone: a contributor could then tell an
admin's agent what to do.

**See also.** `bzh:one-gate` above — the verb the held check stands beside; `bzh:config-apply`
([./configuration.md](./configuration.md)) — the apply that makes many such writes at once.

## A new kind of caller gets its own kind on acts (`bzh:caller-kind-on-acts`)

**Rule.** Give a new way to reach the hub — anything that acts and is not a signed-in person — its own `Via` member, its
own `ViaKind`, its own branch in `act_by`, and an actor selector on the events feed, in the change that admits it.

**Why.** An act is how an operator tells what software did from what a person did. A caller resolved as a session blames
the person, and `Principal.access_key()` takes any `Via` that is neither a session nor an agent for an access key.

**Scope.** A new act by an existing caller needs none of this: it passes the caller's `Principal` to `act_by`
(`bzh:gated-change-records-act`). An access key keeps its own kind whoever holds it. A runner needs no selector: the
operational log already filters by runner.

**Detect.** A member added to `Via` in `src/winter_fleet/hub/auth/reach.py` that `Principal.access_key()` does not
exclude, or that has no `ViaKind` or no `act_by` branch in `src/winter_fleet/hub/domain/accountability/model.py`; a new
credential resolved to `via=Session()`; a kind other than a session's or a runner's absent from `_ACTOR_KINDS` in
`src/winter_fleet/hub/api/events.py`; an `Act` built with a literal `via`.

**Do.** `Agent` in `Via`, `ViaKind.AGENT`, the `isinstance(actor.via, Agent)` branch that records the chunk and node,
and the `agents` selector.

**Don't.** Resolve a new assistant's token to a `Principal` with `via=Session()` because it acts for a person — every
act it makes then reads as theirs.

## Known debt

- **Access keys have no actor selector** (`bzh:caller-kind-on-acts`). `_ACTOR_KINDS` in
  `src/winter_fleet/hub/api/events.py` accepts `agents` and `identity:<id>` only, so an act done with a key is recorded
  under `ViaKind.KEY` but the events feed cannot be narrowed to that key.
