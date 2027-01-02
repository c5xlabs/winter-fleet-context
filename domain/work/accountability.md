# The person work answers to

Every chunk and every cadence answers to one person of its tenant, the **accountable person**: the one the hub looks to
when a step starts. Spoke of the [work hub](../work.md).

## Who it is

Each change is a recorded fact naming the person and the cause, and the newest is in force. It is written in the
transaction that makes the change, so no chunk or cadence ever exists without one.

| What happens                                                                                      | Then it answers to   | Cause         |
| ------------------------------------------------------------------------------------------------- | -------------------- | ------------- |
| A chunk is ingested, or minted by a new work item, a routine run by hand, or an accepted proposal | The caller           | `ingested`    |
| A chunk is promoted                                                                               | The caller           | `promoted`    |
| Chunks are grouped into a promoted chunk                                                          | The caller           | `grouped`     |
| A cadence is created, by hand or by a config file                                                 | The caller           | `created`     |
| A cadence mints a chunk, whether or not it promotes it                                            | The cadence's person | `cadence`     |
| A member's work is handed over                                                                    | The taker            | `handed-over` |

Grouping into a chunk that is not promoted, demoting, requeueing, restarting, migrating or editing a chunk, and editing,
retiring or enabling a cadence leave the person in place. A chunk's detail shows the person and the history of changes.
A cadence's detail shows the person. Lists and live updates show neither.

## Carried-over work

On a hub without sign-in every record answers to the operator, whatever is stored. Each time the hub starts with sign-in
on, work recorded against the operator passes to the member with the highest role in its tenant, then the longest
unbroken membership, then the lowest user id. A tenant with no members keeps the work waiting. When a tenant gains its
first admin, that admin takes the operator's work in the same transaction.

The cause is `carried-over`, as it is for work given a person by the upgrade. A hub administrator may name another
member of the tenant for all work whose newest cause is still `carried-over`.

## What a step may do

A **builder** does its chunk's work and has no access to the hub beyond it. An **agent-operator** is an agent whose step
[acts on the hub](../graphs/nodes.md) with access of its own, on behalf of the accountable person or as an automation
identity. A marked step is one or the other by what its chunk runs as, and an unmarked step is always a builder.

Chunks and cadences run as builders by default. Grouping keeps the surviving chunk's choice. The hub refuses to remove
an identity that a live chunk or a cadence runs as.

With `agent-access` on, the caller may choose the accountable person or an identity instead. The caller must hold every
permission the choice gives, across the tenant and all projects. An identity counts in full here, even for a permission
the accountable person lacks. A refusal names the first missing verb and where it is missing. A key, connection or agent
that ingests or promotes work must also cover the choice for the person who takes responsibility. An agent acting as an
identity still queues work for its person, but cannot pass on permissions that only the person holds. Running as the
person follows a change of responsibility at promotion.

Only a step marked to act on the hub in a chunk running as a person or identity gets a grant. The hub records it when
the visit starts. It carries the accountable person's reach, limited to what the identity also holds if the chunk runs
as one. Only a hub administrator can pass on hub permissions. The runner's own access is unchanged by it. Retries share
the visit's grant. It ends with the visit, and the next visit takes a fresh reading.

With `agent-access` on, the runner holding the route can ask for a token for that grant. Asking again replaces the
token. It lasts 15 minutes from issue or renewal. The holder can renew even after it lapses, but losing the route or
ending the visit ends access.

The hub checks the token before sign-in or a session cookie. The agent acts only in the grant's tenant, with the same
checks as a member, and needs the corresponding hub permission for a hub action. It cannot change its own identity's
grant or role. Without sign-in its person is the operator, still limited by the identity. Each act names the agent's
chunk and node, the identity if any, and the person. Work the agent queues answers to that person.

## What a sentinel may do

While the `sentinels` flag is on, a sentinel also acts on behalf of a person, through the identity its definition names.
It reaches what the person and the identity both hold, read afresh when each event is offered to it. A grant widened
after that gives the event nothing more. It never holds a hub permission, acts only in its own tenant, and cannot change
its own grant or definition to give itself more.

Each conversation has one credential. It works while the runner holds the sentinel and an event it was given has started
and not closed, and never longer than a minute past that event's time limit. Losing the hold ends it at once, and what
was already done stands. The hub checks it before sign-in or a session cookie, so a sentinel is never taken for the
operator, even on a hub without sign-in. A credential that has ended is refused outright.

Each act names the sentinel, its conversation, the event it was working on, the identity and the person. One done
through the sentinel's hub tool also names the call that did it, and so the turn that made the call once that turn
arrives. A call named by anyone else is not recorded.

A sentinel keeps notes from one event to the next, one text for each of its seats. What it saves during an event becomes
the seat's notes only when the event finishes; an event cut short leaves those from before. A person who may edit the
sentinel, and do all that its identity may, can correct them at any time, and a correction is never silently
overwritten. If one was made while the sentinel worked, the same conversation is asked once to merge the two texts. If
it saves no merged text, or the notes are corrected again meanwhile, the person's text stands.

A sentinel can send its operators a report, on its own or about one chunk or proposal it sees. Nobody else can send one,
and nothing else a sentinel says or does counts as a report.

A sentinel may have a daily spend limit. All its conversations count toward it together, over every runner and project,
at billed cost and, where none is reported, an estimate. A run whose cost is known neither way counts nothing. The limit
is judged as an event closes, so the event that reaches it is finished. The sentinel is then paused with the amount, its
events go on queuing, and only a person resumes it. What it spent before that no longer counts toward the limit.

The hub keeps what was said in a conversation, and takes the last of it up to a day after the conversation ends. If the
runner was lost, the record says it may be incomplete. A conversation has an area: its identity's, widened when a later
event finds the identity reaching further, and never narrowed. Two different projects widen it to the tenant. A person
reads it by holding the permission to read transcripts across that whole area, so narrowing an identity opens none of
its past. To anyone else it does not exist. Its notes have an area of their own, and a conversation opened with them has
at least that area. What it saves and reports has the conversation's area, and a correction has the identity's present
one. A correction made while a conversation runs at the seat widens that conversation to cover it, since the sentinel
may be given the text. Notes are read with the permission to read transcripts, and reports with the permission to view
the fleet. Only a reader who views the whole tenant, a sentinel included, is told which runner ran it. A sentinel reads
back the conversations of the seat it runs at, within its identity's present area, whatever its role holds. A change of
lifetime scope moves it to new seats, and the old seats' conversations stay on record for people to read.

## Who can steer the work

With `agent-access` on, changing instructions for work that runs as a person or identity requires every permission that
choice gives now, judged as when it is chosen. While the accountable person is outside the tenant, nobody can make these
changes.

- For a promoted chunk, this covers restarting, changing its graph, intended migration or run-as choice, grouping into
  it, answering a question and adding a note to a decision or requeue. It applies if the current or destination graph
  has a step that acts on the hub, even several graph changes away. A runner's requeue still takes effect when its note
  names no author or the author lacks permission. The hub drops the note and records `note-refused`.
- For a cadence, this covers edits, enabling it and editing a routine or scope it uses in its project. Retiring it takes
  only the usual permission.
- For a graph, this covers minting, enabling, retiring and changing whether work follows the latest version, including
  changes to tenant defaults. If the graph can lead to a step acting on the hub before or after the change, the caller
  must cover every such chunk or cadence that can reach the name from its pin or routine, following all graph changes.
  Finished and unpromoted chunks and retired cadences count too.

A configuration file needs the same permissions for each change. One refusal names the record and stops the whole file.
A record left unchanged needs no permission to edit it.

Two kinds of edit ask only their usual permission. A chunk's urgency, demand and model, effort and harness defaults do
not change what its agents are told. A work item's text does, but whoever may edit the item is trusted with the work it
describes, wherever the item is kept.

## The check at a claim

A runner's claim starts a step, so it is judged by the chunk's person, under the claim lock and in the same transaction
as the route. A removal from the tenant takes the same tenant's lock, so a claim and a removal never cross: the claim is
judged wholly before the removal or wholly after it. A member passes whatever they may do; one holding no verb passes
too. Only a person with no membership fails. For a step that needs a grant the hub always enforces the check. For other
steps the outcome follows the hub's `access.start_check` setting, read at each request or pass, so a change needs no
restart:

- **`log`**, the default: the claim goes ahead and the hub logs `start-unattributed`
  ([../operations.md](../operations.md#event-kinds)), once per chunk per UTC day.
- **`enforce`**: the claim is refused in the type of an unmet prerequisite, which every runner reads as "not now". No
  peek offers the chunk, and it is left out before a hold is judged, so it never stands in front of other work.

## Later starts

A running step finishes even if its person leaves. The hub checks each new visit against the person then accountable.
Under `log` it only warns unless the step needs a grant. When it enforces and that person has no membership:

- **Runner:** The hub checks the next runner step when it accepts a completion or moves a held chunk onto that step
  after a hub step, a landing, a bounce or a restart. The move stands. The runner lets go unless the next step or the
  last step it ran on this route is a shell step. Then it keeps the environment and waits for the next envelope.
  Replaying the completion repeats the answer.
- **Delivery:** The hub checks before submission and again before the visit's first turn. It makes no new submission. An
  existing submission awaiting that turn reads `passed-over`, so others can pass. Once the visit has taken a turn, later
  polls continue even under a replacement submission.
- **Cadence:** The hub checks when an errand is due and again before minting. It mints nothing. Each
  [errand](../cadences.md#when-an-errand-is-due) owes one catch-up run for all its missed moments.

With sign-in on, unfinished chunks and enabled cadences show `awaiting_person` whenever their person has no membership,
even when the check only warns. For a former member the wait dates from the end of membership. For the operator, who
never belonged, it has no start date. Only detail names the person. The marker clears when a member answers for the
work.

## Handing work over

A tenant member who can manage users can hand work to themselves or a tenant admin whose permissions they hold. They can
do so at removal or later. A hub administrator outside the tenant can remove a member but cannot choose a taker. Removal
ends the member's grants and live streams.

When the check enforces, removal withdraws a runner visit's start if the [chunk is paused](../execution/pause.md) and no
runner has reported a lease for that visit. The route stays held. Resuming alone cannot start the step. A late report
restores the start only if the lease predates the withdrawal. The flow driver checks held work on each pass and wakes
when membership, accountability or the setting changes, so work held under `enforce` starts soon after a return to
`log`, except a step that acts on the hub, which stays held.

Handover covers every cadence still present and every unfinished chunk, and every sentinel while the `sentinels` flag is
on. Done, stopped and deleted chunks are finished. For each record the caller must also hold every permission the work
would run with under the taker. This includes hub permissions when the work runs as its accountable person. Cadences
pass first so a run they mint answers to the taker. Each batch checks who still answers for the work under lock. A
promotion that changed the person stands, and repeating an interrupted handover moves only what remains.
