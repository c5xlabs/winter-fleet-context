# Work that holds access

This spoke owns what a write that steers agents with hub access checks beside its gate; the macro-shape hub is
[../system-shape.md](../system-shape.md). The rule follows the slot skeleton owned by `winter-canon:/rule-shape.md`
(`canon:rule-shape`).

## Steering work that holds access takes that access (`bzh:held-work-covers`)

**Rule.** Give every new way to change what a promoted chunk, a cadence or a graph does the held check beside its gate,
so the caller must cover the grant the affected work runs with as that grant stands now. Ask it under the write's lock.
A `RequestHeld` route also asks before the write, to refuse early. Which changes count is the domain model's
([../../domain/work/accountability.md](../../domain/work/accountability.md#who-can-steer-the-work)).

**Why.** Whoever sets an agent's instructions spends its access, so a path that skips the check lends that access to
anyone holding the gate's verb. A check made only before the lock misses a grant or a run-as choice that changes while
the request waits for the lock.

**Exception.** An edit to a work item's own text, and to a chunk's urgency, demand or model, effort and harness
defaults, takes its gate alone; the domain section above says why.

**Scope.** Covers a path that reaches the change indirectly: a configuration document, a routine or scope a cadence
uses, a tenant default, a hub-wide sync, and a runner forwarding a person's note. Pausing, resuming, stopping,
completing, demoting or releasing a chunk, requeueing it without a note, and retiring a cadence take their gate alone.
Enabling a cadence, and retiring or enabling a graph, do not. A handover asks the same of the grant the work would have
under its taker.

**Detect.** No census finds a missing check. For each new or changed write to a chunk, cadence, routine, scope, graph or
tenant default, ask: *could this change what an agent-operator is told, which steps it runs, or what it runs as?* If so,
find the check on its path, under the write's lock. It takes the form its caller allows:

| The write comes through                     | The check                                                    |
| ------------------------------------------- | ------------------------------------------------------------ |
| A route on a chunk, cadence, routine, scope | `RequestHeld`                                                |
| A route on a graph or a tenant default      | `RequestHeldGraphs`                                          |
| A configuration document                    | `HeldApply`                                                  |
| A hub-wide graph sync                       | `TenantSyncChecks`                                           |
| A runner's requeue note                     | `RunnerNoteAccess`, which drops the note and not the requeue |
| A handover                                  | `choice_refusal` over the taker, in `hub/auth/grants.py`     |

A comparison of reaches written in a route is a breach too: `hub/auth/run_as.py` owns it.

**Do.** `held.chunk(chunk, to_graph)` before the restart, then `check=partial(held.locked_chunk, to_graph)` into the
service that restarts it. A graph write passes `check=held.check`.

**Don't.** A new `POST /chunks/{id}/instructions` gated on `chunk:control` alone: a contributor could then tell an
admin's agent what to do.

**See also.** `bzh:one-gate` ([./one-gate.md](./one-gate.md)) — the verb the held check stands beside;
`bzh:config-apply` ([./configuration.md](./configuration.md)) — the apply that makes many such writes at once.
