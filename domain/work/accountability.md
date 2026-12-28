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

## The check at a claim

A runner's claim starts a step, so it is judged by the chunk's person, under the claim lock and in the same transaction
as the route. A removal from the tenant takes the same tenant's lock, so a claim and a removal never cross: the claim is
judged wholly before the removal or wholly after it. A member passes whatever they may do; one holding no verb passes
too. Only a person with no membership fails, and what follows depends on how the hub is composed:

- **Warning**: the claim goes ahead and the hub logs `start-unattributed`
  ([../operations.md](../operations.md#event-kinds)), once per chunk per UTC day.
- **Enforcing**: the claim is refused in the type of an unmet prerequisite, which every runner reads as "not now". No
  peek offers the chunk, and it is left out before a hold is judged, so it never stands in front of other work.

## Later starts

A visit whose start is on record finishes even if its person leaves. The check runs again for the next runner step, the
first turn of a delivery visit and each cadence mint. By default it only warns. When it enforces:

- A completion still counts. If the next runner step cannot start, the runner lets go unless either step is a shell
  step. Then it keeps the environment and waits for the next envelope. Replaying the completion repeats the answer.
- Delivery skips a submission with no turn yet. Replacing a submission does not erase a turn the visit already took.
- A cadence owes one run for all the moments missed while it waited.

With sign-in on, unfinished chunks and enabled cadences whose person has left show `awaiting_person` even when the check
only warns. Only detail names the person. The marker clears when the person returns or the work changes hands.

## Handing work over

A tenant member who can manage users can hand work to themselves or a tenant admin whose permissions they hold. They can
do so at removal or later. A hub administrator outside the tenant can remove a member but cannot choose a taker. Removal
ends the member's grants and live streams.

Cadences pass first so a run they mint answers to the taker. Each batch checks who still answers for the work under
lock. A promotion that changed the person stands, and repeating an interrupted handover moves only what remains.
