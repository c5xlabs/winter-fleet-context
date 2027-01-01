# Pause

What an operator's pause stops, what keeps running, and what happens to the claim. Spoke of the
[execution hub](../execution.md).

Operator controls are declarative state, not commands: pausing appends a fact, and there is no directive queue. The
fleet's brake, the runner's own, and the per-chunk pause record nothing when they already stand as asked
([Runner-level pause](#runner-level-pause), [Per-chunk pause](#per-chunk-pause)).

## Runner-level pause

A runner-level pause has two independent brakes: the fleet's, set at the hub and read by the runner on its own contact;
and the runner's own, set on its machine — so it holds with the hub unreachable — and reported up to a hub that never
sets it. Effective paused is the OR of the two brakes, each cleared only where it was set.

The fleet's brake stops new claims and nothing else: a chunk already in flight runs to completion. The runner's own
brake also starts no process at all — no next attempt, no judgement, no resume of a dormant session — so an in-flight
chunk halts at its next step boundary, and neither a stalled worker's reap, nor the reap of a worker past its time
limit, nor an exhausted attempt's escalation fires until it lifts; nor does a refused launch's version or
scratch-directory escalation, since under that brake no launch is attempted to be refused. Two things still happen under
it. A lease minted but never spawned is reaped: it is crash residue with no live work behind it. And an operator restart
that fences out a worker is honored at once, unless a per-chunk pause holds the chunk
([Per-chunk pause](#per-chunk-pause)): the displaced worker, already at a stale epoch, is killed and its attempt closed,
and only the re-entry into the moved node waits for the brake to lift — as does a restart-resume after downtime, which
preempts a fenced-out session rather than waking it.

Setting the fleet's brake while it already stands as asked records nothing: the standing pause keeps who set it and
when.

The hub refuses a registry-paused runner's claim outright — a distinct `403` denial, not the `409` of a lost
exactly-once claim race — enforced hub-side whether or not the runner has mirrored the flag.

The runner's own brake is not only operator-set: it also engages itself when the runner's spend over its trailing
ceiling window reaches the configured ceiling, the reason naming the ceiling, the window, and the spend. The operator
and the ceiling are its only engagers — a subscription's usage limit holds the runner back without braking it
([./throttling.md](./throttling.md)). Either way only an operator clears the brake; the runner never lifts it on its
own, even once the window's spend has fallen back under the ceiling.

Engaging the runner's own brake while it is already engaged records nothing, whoever engages it: the standing pause
stays as it was recorded. So an operator's pause over a brake the ceiling engaged keeps the ceiling's reason and records
no operator pause, and a second operator pause adds nothing to the first. Clearing a brake that is not engaged records
nothing either.

For shell work the local brake lets a command already running finish, but blocks each subsequent launch until lifted.

## Per-chunk pause

Per-chunk pause is a third independent lever: it interrupts the target chunk's in-flight worker, killing only a survivor
of that interrupt, while keeping its claim — detach's counterpart, the lever that retains the route. Which statuses
admit a pause, what survives one, and how resume recovers it are owned by [../work/statuses.md](../work/statuses.md)
(`paused`); resume respawns a parked agent session under its unchanged session id. Shell work has no session: pause
cancels the active command, and [shell recovery](./fencing.md#shell-attempts) governs retry or delivery on resume.

Pausing a chunk that is already paused, or resuming one that is not, records nothing, whether a person or a runner asks:
the standing pause keeps who set it and when.

A person signed in to a runner may pause or resume a chunk there, and the hub judges that person as it would had they
asked the hub itself: one who may not control the chunk's project now is refused, whatever the runner allows. An ask
that names no person is judged as the runner's own.

An interrupted worker is given a bounded wait to finish before it is killed. A runner host's graceful shutdown gives the
workers it interrupts that same wait, one allowance shared across a runner's workers. The operator sets the wait for the
whole host, and a host that sets none allows one minute.

A paused chunk starts no worker by any path: a step the hub applied into a next node, or a pending requeue, holds the
binding instead, and the node is entered once the pause lifts.

A per-chunk pause does not stop an attempt's time limit, which runs on the wall clock from the lease's mint: a session
resumed past its limit is reaped ([./recovery.md](./recovery.md#reap)).

Pause does not freeze the chunk: an operator restart recorded while paused still mints its own epoch, and resume then
re-enters the moved node instead of the parked session ([../work/restart.md](../work/restart.md)). The pause outranks
the restart's fence: the fenced-out worker is parked, not killed, and the runner honors the move — preempting the worker
and re-entering the node — on the tick after the pause lifts.

On a hub that enforces the start check, removing a chunk's accountable person while it is paused withdraws the start of
a step no runner has yet reported beginning. Resuming does not start that step: the claim stays held, and the step waits
until the work answers to a member again, by a handover or the person's return, or the hub stops enforcing, which frees
any step that does not act on the hub ([../work/accountability.md](../work/accountability.md#handing-work-over)).
