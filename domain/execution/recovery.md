# Recovery

What happens when a lease expires, an attempt is exhausted, or a chunk must change runner. Spoke of the
[execution hub](../execution.md).

## Reap

Reap expires a lease with no live work behind it: one minted but never spawned, or one whose worker is alive but no
longer beating. It also expires a lease whose live worker has run past the attempt's time limit, measured on the wall
clock from the lease's mint, however recently that worker beat; a lease both past its limit and no longer beating is
reaped once, for the limit, and the failure names the limit. A lease with no limit is never reaped for its age. The
limit is the node's `time_limit_seconds`, else the runner's setting for nodes that omit it, fixed when the lease is
minted, so a changed setting reaches only later leases. Reap ends the attempt — retry, or escalation on exhaustion
([../humans/escalation.md](../humans/escalation.md)) — never by itself the chunk's tenure or environments.

A worker that has exited is never reaped: its exit is its done declaration, and judging it belongs to the step that
advances the chunk. Even an error-during-execution exit is never reaped: the runner never observes exit status, so
nothing exists to branch on — the backstop is the node's declared `produces:` plus the empty-delivery refusal at
delivery time, catching what the errored exit failed to produce regardless of exit status.

An exit the harness's own provider itself reports as overloaded is neither reaped nor judged: it resumes the same
session in place after a bounded, growing wait, spending no retry. The wait is the runner's to set: a first wait, a
minute unless configured, doubles with each consecutive overload on the one lease up to a cap, fifteen minutes unless
configured. At a set streak of consecutive overloads, five unless configured, the lease stops waiting and falls through
to an ordinary judged exit. A runner refuses a cap below its first wait. Unpausing the chunk ends the wait: a per-chunk
pause that lands during it parks the session, and lifting that pause resumes the session at once, however much of the
wait remained ([./pause.md](./pause.md#per-chunk-pause)).

A launch the harness refuses because its version changed since the runner advertised it is not left for reap: nothing
was started, so it is relaunched once on the version just observed, and a refused relaunch escalates the chunk
([../humans/escalation.md](../humans/escalation.md)), spending no retry.

## Requeue

Requeue names two operations. The hub's supersedes the escalation and releases the route. A chunk requeued at a runner
node returns to the queue for the next claimant; one requeued at a hub-executed node is taken again by the hub's flow
driver; one requeued at a human-judged node runs no step there, and whether it waits on a person is
[../humans/gates.md](../humans/gates.md)'s. The hub's requeue records who requeued, and may carry their note
([../humans/asks.md#a-persons-note](../humans/asks.md#a-persons-note)). The holding runner's own — the hand-back after a
takeover ([../humans/takeover.md](../humans/takeover.md)) — keeps route, environments, and tenure, re-attempting the
current node in place against its existing retry budget. It too may carry the person's note, recorded under the runner's
name, since the runner knows no person; the note binds later sessions exactly as the hub's does. The runner refuses its
own requeue of a chunk holding no environment there; that chunk is requeued at the hub instead. It also refuses while it
is recovering or releasing the chunk's environment binding. A requeue asked while one is already pending changes
nothing, even then, and any note it carries is dropped. A later re-attempt waits until the local binding matches the
authoritative route ([./acquisition.md](./acquisition.md#the-route)); a mismatch is reconciled safely before work
continues.

## Detach

Detach is an operator's forcible release of a chunk from its runner: it releases the route and supersedes nothing, so
the chunk re-derives on its remaining facts — ready only when nothing else holds it — and the next claim's reserved
epoch fences the old runner out. The next holder's attempt spends no retry. Detach stays legal at `delivering` — the
operator's forcible lever, as a forced retirement is ([./retirement.md](./retirement.md)) — and is refused on a terminal
chunk whose route is only its finisher's leftover, which holds no claim to release.

Detach **ends** the chunk rather than parking it: the worker is killed and the session is discarded, not resumable — the
inverse of a per-chunk pause's park, which keeps the same session for a later resume ([./pause.md](./pause.md)).

## Release

Release is the holding runner's own giving back of a running chunk mid-graph, so that another runner — or the same one,
later — claims it from the queue. Tenure goes back as with detach: the route is freed, nothing is superseded, and no
epoch is bumped. The chunk re-derives on its remaining facts at its current node, `ready` only when nothing else holds
it; an escalation can leave it `needs_human`. The next claim's reserved epoch fences the old holder out; the next holder
enters the node cold, in fresh environments, and no retry is spent.

After tenant and applicable route authorization, release judges the first applicable refusal in this order:

1. The caller does not hold the route. An ordinary or throttled release also requires a claim-holding route, so a
   terminal finisher's leftover route is not held for this purpose.
2. The chunk's status or recovery eligibility does not admit the release.
3. The observed epoch is not the chunk's latest.
4. The required route or binding observation has changed.

Ordinary and throttled release require `running`; throttled release also fences on the observed route's identity.
Recovery for an incomplete binding admits `running` or `needs_human`; active-dormant recovery admits only `running`.
Both recovery releases require no open pause and no decision for the current visit. They fence on the observed route's
identity, workspace, and environment identifiers, comparing the identifiers without regard to order. Incomplete-binding
recovery additionally requires the local environments or their workspaces to differ from the route's binding.

Ordinary release uses the configured route-token mode; throttled and incomplete-binding release enforce the token, and
active-dormant release requires no route token. None judges whether letting go is wise — that is the caller's judgement.
An ordinary release carries a reason the hub records and never interprets.

## Reassignment

Reassignment moves a held chunk to another runner — the supported exception to stickiness. A new environment can be
rebuilt for the new holder. Work not yet pushed as a commit does not survive the move.
