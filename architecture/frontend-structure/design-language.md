# The design language

How a screen reads: the role each colour plays, when a section becomes its own panel, and how a dense row says its
status. These are the choices no kit part makes for you. A spoke of the
[frontend structure hub](../frontend-structure.md); the rules follow the slot skeleton owned by
`winter-canon:/rule-shape.md` (`canon:rule-shape`), rule-per-section.

## Repeated shapes

Reach for the part before arranging anything. Each lives in `fleet/lib/kit/` and owns its own spacing, separators, and
type, so a screen names the part and leaves the look to it; `bzh:frontend-kit-floor` in [`./kit.md`](./kit.md) is the
rule behind that.

| Part             | Reach for it when                                                          |
| ---------------- | -------------------------------------------------------------------------- |
| `KitRecordHead`  | A detail pane opens on a record: its name, its meta, and its actions       |
| `KitPanelStack`  | A pane or page holds more than one panel                                   |
| `KitPanel`       | A section is a subject of its own (`bzh:frontend-panel-or-section`)        |
| `KitSectionHead` | A section belongs to the subject of the panel around it                    |
| `KitFactList`    | A record's fields read as label and value                                  |
| `KitProseBlock`  | An agent wrote the prose, or will read it                                  |
| `KitDividedList` | Like items follow one another in a panel                                   |
| `KitDotJoin`     | Short parts share one line                                                 |
| `KitRef`         | Text is a chunk, run, finding, commit, or branch identifier, linked or not |
| `KitLink`        | A link's text is a name rather than one of those identifiers               |
| `KitBadge`       | A status is a word                                                         |
| `KitGlyph`       | A status has no room for a word                                            |

## Colour says what a thing is (`bzh:frontend-colour-roles`)

**Rule.** Choose a colour by the role the text or mark plays, and spend gold only on a ref, a row's own subject, or a
headline number.

| Role           | Plays it                                                                                        |
| -------------- | ----------------------------------------------------------------------------------------------- |
| `--c-name`     | A record's own name, at the head of its detail                                                  |
| `--c-body`     | Body text, and any value in a `KitFactList`, a date or a version included                       |
| `--c-meta`     | What qualifies something else: a date, a version, a count in passing, a runner named on a chunk |
| `--c-meta-dim` | An absent value or a tertiary hint                                                              |
| `--c-ref`      | Gold. A chunk, run, finding, commit, or branch identifier, wherever it appears                  |
| `--c-emphasis` | Gold. The subject of a row in a list, or a headline number such as spend or a needs-you count   |
| `--c-link`     | A named link, unless its text is a ref or the row's own subject, which stay gold                |
| `--c-selected` | The selected or active one, a tab and a nav item included                                       |
| `--c-accent`   | Something lit or changed that is neither a link nor a selection                                 |
| `--c-good`     | A status that is well                                                                           |
| `--c-warn`     | A status that wants caution: blocked, braked, waiting on a person                               |
| `--c-bad`      | A status that has failed                                                                        |

`fleet/src/lib/core/design/tokens.css` owns the full set, the washes and the neutral among them. A hue that names a
category, such as a graph node's kind, is a `--viz-*` token there and plays no role.

**Why.** Gold tells the operator where to look, and every field seems important to whoever is building it. Once dates
and versions are gold, the chunk id beside them stops standing out.

**Scope.** The choice of role. That a stylesheet names a role rather than a hue is held by `web:structural-gate`'s
palette sweep, and which tone a status resolves to is `bzh:frontend-formatters`'s
([`../../standards/frontend.md`](../../standards/frontend.md)).

**Detect.** For each `--c-emphasis`, ask which row's subject or which headline number it marks; a date, a version, a
fact's value, a state, or a selection is none of them. Look too for `--c-ref` on anything but the five kinds of
identifier the table names, one of those five in any other colour, and a status role used to decorate.

**Do.** In a list of routines the routine's name is `--c-emphasis` and its graph is `--c-meta`. Open that routine and
its name is the `KitRecordHead`'s, its graph a `KitLink`, and each recent run's id a `KitRef`.

**Don't.** `.last-swept { color: var(--c-emphasis); }` on a date, because the date felt important.

## A panel is a subject of its own (`bzh:frontend-panel-or-section`)

**Rule.** Give a section its own `KitPanel` when a person would come to the page for it alone, and otherwise put it
under a `KitSectionHead` in the panel whose subject it elaborates.

**Why.** A border says that something else starts here. When every section has one, the page stops showing which parts
belong together.

**Detect.** Ask what the section answers. "What is this record?" belongs to the record's panel; a different question,
such as how it is trending, what it holds, or what it tells an agent, is a panel. A panel holding one fact or a line of
text is usually a section, and so is a panel nested inside another.

**Do.** A routine's pane stacks its record, its proposal counts, its activity, and its strategy, each a panel. Its
recent runs and related scopes are short lists that fill out the record, so they sit under section heads in the first.

**Don't.** A "Related scopes" panel holding two slugs, between the record and its activity.

## Status never rests on colour (`bzh:frontend-status-not-colour`)

**Rule.** Say a status in a dense row with a word or a glyph, and let colour only reinforce it.

**Why.** An operator who cannot tell the hues apart, or is scanning quickly, has nothing to read in a coloured dot or a
tinted row.

**Detect.** Imagine the row in grey. If two states then look the same, the status rests on colour: a dot that differs
only in tone, a tinted row, a name recoloured when its record fails.

**Do.** `<fleet-kit-badge [tone]="lifecycleTone(true)">retired</fleet-kit-badge>` in a list row, or a `KitGlyph`, whose
label names the state, where a word will not fit. A status light may sit beside the word.

**Don't.** A red dot beside a run as the only sign that it failed.

## Known debt

- `bzh:frontend-status-not-colour`: a card in the Fleet page's list (`hub/src/app/runners/fleet-view.html`) shows its
  connection only by its status light and a dimmed row, so an online runner and a paused one differ only in hue.
