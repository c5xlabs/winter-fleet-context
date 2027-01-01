# Work and its person

This spoke owns how the hub's code keeps work answering to a person: who a newly minted record answers to, and what
every start asks before it begins. The macro-shape hub is [../system-shape.md](../system-shape.md). Who work answers to,
and what happens when that person leaves, is the domain model's
([../../domain/work/accountability.md](../../domain/work/accountability.md)). Every rule here follows the slot skeleton
owned by `winter-canon:/rule-shape.md` (`canon:rule-shape`).

## A minted record is given its person as it is inserted (`bzh:mint-names-person`)

**Rule.** Write the person a new chunk or cadence answers to in the function that inserts its row, on the same
connection, with `insert_accountable` (`src/winter_fleet/hub/store/internal/accountable_rows.py`). The service that
mints decides who that is: the caller, `person_of(by)`, when someone asked for the work, and the person the starting
record answers to when a record started it. For a chunk it passes them as an `AnswersTo` with the cause, and with the
act's id when the mint is an act. For a cadence it passes the `ConfigChange` that creates it: `insert_cadence` takes the
person from its `actor`, a user id, and the act from its `act_id`.

**Why.** A start is judged by this person, so a record inserted without one answers to the operator, who is no member
once sign-in is on, and its work is held with nobody at fault. A person written in a later transaction leaves that gap
open to a crash.

**Scope.** A new route or service that mints a chunk goes through the chunk insert that already exists,
`insert_chunk_rows`, and only chooses the `AnswersTo`. An agent or an access key is a `Principal` whose `user_id` is its
person, so `person_of(by)` is right for it too; its identity is never the accountable one. A later change of person —
promoting, grouping, a handover — appends a new fact in the unit that makes the change, through
`IWriteAccountableRepository.record` or, in an identity unit, `insert_accountable`. A new kind of record that starts
work gets its own `Subject` kind, and its table joins `TABLES` in `tests/support/accountable_census.py`.

**Detect.** The census in `tests/guards/test_accountable_census.py` (`blizzard:unit-test-scoped`) fails a function that
inserts into a table it names without calling `insert_accountable` itself, and any inserting function missing from its
list. It cannot tell whether the person is the right one. By eye: a cadence's mint that passes the caller or the
cadence's editor; an `AnswersTo` built from an identity, a runner or a username; a mint whose act id is left out.

**Do.** `AnswersTo(person_of(by), AccountableCause.INGESTED, act.act_id)` for a route a person called, and
`AnswersTo(verdict.user_id, AccountableCause.CADENCE)` for a cadence's mint, where `verdict` is the start check's own
reading of the cadence's person.

**Don't.** Insert the chunk, commit, then record its person in a second unit, or add a second function that inserts into
`chunks` and leaves the person to its callers.

**See also.** `bzh:gated-change-records-act` ([./one-gate.md](./one-gate.md)) — the act the same unit records;
`bzh:actors-by-user-id` ([./store-facts.md](./store-facts.md)) — why the person is a user id.

## A start asks whether its person is still a member (`bzh:start-asks-check`)

**Rule.** Ask `StartCheck.judge` (`src/winter_fleet/hub/domain/accountability/start_check.py`) before anything starts
work for a chunk or a cadence, inside the locked unit that records the start. When the person has left, do not start if
`StartCheck.enforces()`, or if the step acts on the hub, whatever the setting. Otherwise start, and record
`start-unattributed` with `EventLogService.record_daily` in the same unit.

**Why.** A start that never asks lets a departed person's work go on with nobody knowing. A verdict read before the lock
can cross the removal it was meant to see.

**Scope.** A start is a visit to a node or a cadence's mint. A visit is judged once: while the chunk has a live
`step_starts` row (`has_live_step`), its retries, resumed sessions and later polls are not judged again. An offer leaves
out every chunk whose start would be refused because its person left. `StartCheck.withheld` names those only when the
hub enforces, and none under `log`, so an offer also leaves out, under `log`, the chunks in `StartCheck.departed` whose
next step acts on the hub, as `_withheld` in `src/winter_fleet/hub/api/queue.py` does. Neither takes a lock or decides
anything: the start still asks. `PersonLeft` is the only refusal; a person who lost every verb is admitted, and is
refused later at the act they may not do. What each kind of start does when it is held is the domain model's
([../../domain/work/accountability.md](../../domain/work/accountability.md#later-starts)).

A new start goes through the seam for its kind:

| The start                                      | Its seam                                                                |
| ---------------------------------------------- | ----------------------------------------------------------------------- |
| A runner's claim                               | `ClaimAdmission.node`, with the verdict `ClaimService` read             |
| A runner step a movement lands a held chunk on | `RunnerStarts.plan` in the movement's unit, then `RunnerStarts.record`  |
| A step the hub runs                            | `IFlowStarts` in `FlowLineReconciler`, before submission and first turn |
| A cadence's mint                               | `StartCheck.judge` on the cadence, in the unit that mints               |

Every write that ends a visit calls `end_visit` itself, except `_repin_by_restart`, whose caller `record_restart` ends
the visit in the same transaction. A live row left behind reads as a visit already judged, so the next start would skip
the check.

**Detect.** The census in `tests/guards/test_step_start_census.py` (`blizzard:unit-test-scoped`) fails a write to a
table that ends a visit without `end_visit`, and any such write missing from its list. The invariant
`hub:step-start-agrees` reports a claimed worker step with no live row. No census finds a start that never asks. For a
new call to `start_visit`, `record_route`, `start_moved_visit` or `take_turn`, or a new mint made with no person asking,
ask: *where is the verdict, and was it read under this lock?*

**Do.** `verdict = self._starts.judge(cadence, transaction=locked)`, then
`if isinstance(verdict, PersonLeft) and self._starts.enforces(): raise CadencePersonLeft`, before the mint in that unit.

**Don't.** Test membership in the route, compare the person's verbs, or call `withheld` or `departed` before the unit
and start on its answer.

**See also.** `bzh:write-reestablishes-read` ([./exclusive-writes.md](./exclusive-writes.md)) — why the verdict is read
under the lock; `bzh:held-work-covers` ([./held-work.md](./held-work.md)) — who may change work whose steps act on the
hub.

## Known debt

- **A sentinel's person is not in the census** (`bzh:mint-names-person`).
  `src/winter_fleet/hub/domain/sentinels/service.py` records it through `IWriteAccountableRepository` in the unit that
  creates the sentinel, not in the store function that inserts the row, and `TABLES` names only `chunks` and `cadences`.
