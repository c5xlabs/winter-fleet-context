# Operator-facing copy uses the claim vocabulary and the product's names (`bzh:operator-vocabulary`)

Slot skeleton: `canon:rule-shape` (`winter-canon:/rule-shape.md`), at file-per-rule granularity.

## Rule

Operator-facing copy — web UI strings, CLI help text, `docs/` operator prose, the README, and change-note bodies — uses
the terms [`domain/execution/claim-vocabulary.md`](../domain/execution/claim-vocabulary.md) (`bzh:claim-vocabulary`)
defines, and never one of that taxonomy's barred internal terms.

It calls the product Winter Fleet, with the role, hub or runner, where a surface belongs to one, and shows a live
command as `winter hub` or `winter runner`. The app header's wordmark is the short form, "winter" over the role. A
command that runs or maintains the services is `winter-fleet`, and so is a runner command where the host may be stopped.
"Blizzard" stays in what still carries it: file names, machine keys, recorded data, anything a user named, and the
former `blizzard` commands where a page is about them.

## Why

Blizzard has one agreed vocabulary for what a chunk action does to a runner's claim; an operator reading a control's
label or tooltip should never have to learn one of blizzard's internal terms to understand what it does. One product
name, and the one command that answers it, keeps a reader from wondering whether two are meant.

## Scope

Binds change-note bodies (`bzh:change-note`) as it binds `docs/` operator prose and the README. It binds only copy a
change **authors or edits** — it does not indict copy no change has touched. Known, undischarged by this rule alone: the
sections of `docs/deployment/control-verbs.md` that still carry barred terms, `winter hub chunk` help text, and the
board surfaces beyond the chunk detail dock. A change touching any of those still owes this rule at the copy it edits.

## Detect

A term [`domain/execution/claim-vocabulary.md`](../domain/execution/claim-vocabulary.md) §Internal terms bars, appearing
in a UI string, CLI help text, or operator doc prose the change under review authors or edits; a term the taxonomy
defines used with a different meaning than the table gives it. "Blizzard" naming the product, or a `blizzard` command
given as the one to run, in that same copy.

## Do

*"Claimed by runner-2"*, *"Releases runner-2's claim: ends the agent's session and releases its environment"* — the
taxonomy's own terms, in its own meanings. *"Sign in to Winter Fleet hub"*, *"run `winter hub chunk requeue <chunk>`"*.

## Don't

*"Route: runner-2"*, *"Detach frees the route"* — internal terms surfaced to an operator. *"Run
`blizzard hub chunk requeue <chunk>`"* — a replaced command.

## See also

- `winter-canon:/enforcement-channels.md` (`canon:enforcement-channels`) — this rule binds through the target's own
  conformance (the chunk detail dock and `MachineDetailHeader`) and the chunk graph's `review` node-step's faceted
  review of blizzard's `standards/` tree. `blizzard:docs-references` gates the form of a command in `docs/` and in what
  the product suggests; the terms and the product name have no mechanical gate.
