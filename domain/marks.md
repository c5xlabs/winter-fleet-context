# Marks

A **mark** is the small sign a person recognises a record by at a glance: one emoji, or one small image. A host, a
runner, a graph, each of its nodes and ends, and an urgency may each carry one. Part of the [domain model](./index.md).

## What a mark may be

A record carries at most one mark, and carrying none is ordinary. The same bounds hold for every kind of record:

- **An emoji** is a short sign of at most 16 code points, never a word: a letter from A to Z in either case, a space, or
  a control character is refused, and a digit, `#`, or `*` stands only as part of a keycap emoji.
- **An image** is a PNG or a WebP of at most 32 KiB. What it is gets judged from the image itself, not from what it is
  called, and SVG is always refused, because an SVG can carry script.
- **Never both.** Stating an emoji and an image together is refused rather than one being chosen.

## What a mark is for

A mark is for people to read and nothing else. It need not be unique, no reference is resolved by it, and no decision
about work reads it. The record's name stays its name: where space is tight the mark may stand in place of the name,
with the full name still available to the reader, and elsewhere the two stand side by side. A record with no mark, or
whose image cannot be shown, is shown by its name, never by a blank. So is a node known only by its name, since
same-named nodes of different graphs may carry different marks.

A mark belongs to its record's tenant, its image included ([./tenancy.md](./tenancy.md)).

## Who sets each mark

- **A graph's, its nodes' and its ends'** are authored in the graph's definition and frozen with it
  ([./graphs/identity.md](./graphs/identity.md) §What an identity freezes). Under `ends`, only `done` and `stopped` may
  be marked, each independently. A chunk's final step and the corresponding history entry take their mark from the graph
  the chunk ended on.
- **A host's and a runner's** are set on the machine and reported to the hub, which holds the last one it accepted
  ([./execution/hosts.md](./execution/hosts.md) §Marks).
- **An urgency's** is set at the hub, as part of its record ([./work/urgency.md](./work/urgency.md)).
