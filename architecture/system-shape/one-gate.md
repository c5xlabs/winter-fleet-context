# One gate per tenant route

This spoke owns how a hub tenant route decides whether its caller may act; the macro-shape hub is
[../system-shape.md](../system-shape.md). Who holds which verbs where — roles, grants, reach — is the domain model's
([../../domain/tenancy.md](../../domain/tenancy.md)). Every rule here follows the slot skeleton owned by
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
