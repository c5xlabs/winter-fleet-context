# Contributing

## Read first

- [context/authoring.md](./context/authoring.md): writing or reshaping a rule, or moving one
- [index.md](./index.md): finding the rule a change touches

## Delivery

- **Landing**: pull request. Every change to `master` arrives through one, a maintainer's included, because every agent
  working on Winter Fleet loads these rules from this branch.
- **History**: merge commits, on a protected branch that refuses force pushes and deletion. Merging keeps the exact
  commits the checks passed, which other repositories follow. A maintainer's change may be rebased instead.
- **Required checks**: `gate / dprint + rumdl + vale`, `gate / registry-drift + lint-markdown-style script tests` and
  `gate / reference lint`, enforced on pull requests. No approval is required: the checks and the cold evaluation a new
  rule owes cover what a second reader would catch.

## Commit messages

Conventional Commits with the subsystem the change touches as the scope, such as `architecture`, `standards` or
`verification`, or `blizzard-context` for a change that spans them. Most changes here are `docs`.

## Checks

A change passes the verification methods in [verifiability.md](./verifiability.md) before it lands. Those methods follow
winter-canon's [verifiability matrix](https://github.com/c5xlabs/winter-canon/blob/master/verifiability-matrix.md)
convention, which governs how a repository declares them.
