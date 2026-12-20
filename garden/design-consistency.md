# The `design-consistency` axis

The gardening axis that holds the board and the panel to the design language
[`../architecture/frontend-structure/design-language.md`](../architecture/frontend-structure/design-language.md)
declares. A spoke of the [garden registry](./index.md); the four fields below are the shape `canon:gardening-axes`
requires.

## Evaluates

Screens that read differently from the rest of the suite while every gate stays green, because a gate can hold a
stylesheet to the role tokens but not say whether the role was the right one. Concretely, on this target:

- A colour whose role is not the part the text or mark plays, gold spent on an ordinary value above all.
- A section given a panel it does not earn, or a subject of its own left under a section head.
- A status in a dense row that only its colour tells apart.
- A repeated shape arranged by hand where a kit part covers it, or built from a part meant for something else, so that
  it looks unlike the same shape elsewhere.

## Scope

| Slug     | Ground                                                                               | Rendered in                                         |
| -------- | ------------------------------------------------------------------------------------ | --------------------------------------------------- |
| `hub`    | The screens of the hub app, `blizzard/web/projects/hub`                              | The env's running board, as `web:manual-board` does |
| `runner` | The screens of the runner app, `blizzard/web/projects/runner`                        | The env's running panel, as `web:manual-panel` does |
| `kit`    | The kit's parts, `blizzard/web/projects/fleet/src/lib/kit`, and their `Kit/` stories | The workshop, as `web:manual-workshop` does         |

In `hub` and `runner` a screen is one page the app's routes open, `src/app/shell/app.routes.ts` and the route files it
loads. A list and the detail it opens beside it are one screen, a page served only to a phone is a screen of its own,
opened in a phone viewport, and a redirect or a shell that only holds tabs is none. In `kit` each part with stories is a
screen.

A screen includes the shared `fleet` pieces it renders. A departure in a piece both apps render is opened under `hub`
alone, and one in a kit part under `kit` alone.

### Judging a screen

A run judges every screen in its scope twice, and a screen counts as judged only once both are done:

- **In a real render.** Stand it up by the Setup of the method the table names, in
  [`../verification/blizzard/manual-web.md`](../verification/blizzard/manual-web.md). For `hub` and `runner`, seed the
  env with the `starter` world ([`../tooling/store-seeding.md`](../tooling/store-seeding.md) §Seeding a whole world), so
  the screens hold records; a screen whose main content it leaves empty is unjudged. A run borrows the method's Setup
  and none of its Steps, which prove a change.
- **In source.** Read the templates and stylesheets behind the screen, for the role each colour names and the part each
  shape is built from.

A scripted walk at fixed widths is not part of a run.

## Criteria

The design-language document named above owns every rule this axis judges by, and its Repeated shapes table says which
kit part a shape calls for. Where the table leaves a part's use open, the part's own source and stories under
`blizzard/web/projects/fleet/src/lib/kit` show what it is for. A finding is one judged departure with every place it
occurs, not one per occurrence, and cites the rule or the kit part departed from.

Where something else already owns a judgement, this axis does not make it (`winter-canon:/enforcement-channels.md`):

- Outside the kit, a stylesheet naming a hue rather than a role, or chrome the kit-floor sweep refuses, is
  `web:structural-gate`'s. A kit part may name a hue, so the hue itself is no finding there, but the role it plays is
  judged; the gate refuses a kit stylesheet only `--amber-hi`.
- Whether a story still renders is `web:story-render`'s.
- A hand-built copy that looks the same as its kit part is the [`architecture`](./architecture.md) axis's, under
  `bzh:frontend-kit-floor`. One that looks different is in range here.

## Measurement

Every run records, findings or none, per scope swept:

- Findings opened.
- Screens judged, out of the screens in the scope, naming each one left unjudged and why.
