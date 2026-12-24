# ❄️ winter-fleet-context

Engineering governance for [Winter Fleet](https://github.com/c5xlabs/winter-fleet): the rules its agents build to and
its reviewers judge against. It is not a product, or an extension to adopt for a capability; the applications below
follow it. A workspace that develops Winter Fleet installs it so the rules load into every agent there, and that adds
its Markdown and reference checks to the workspace's lint.

## 🎯 What it governs

- **[winter-fleet](https://github.com/c5xlabs/winter-fleet)**: orchestration for autonomous fleets of coding agents
- **[winter-fleet-mock](https://github.com/c5xlabs/winter-fleet-mock)**: the stand-ins Winter Fleet is built and tested
  against

These rules are particular to Winter Fleet, so another project would replace them rather than install them. As a worked
example of governance a real system enforces, they are free to read and fork: [index.md](./index.md) routes to every
one.

## 🏔️ Governed by

- **[winter-canon](https://github.com/c5xlabs/winter-canon)**: universal conventions for agent-facing markdown and
  harness structure, which these rules are written to
- **[winter-context](https://github.com/c5xlabs/winter-context)**: the engineering governance shared by every Winter
  application, Winter Fleet included

## Contributing

winter-fleet-context is built by the [Winter Fleet](https://github.com/c5xlabs/winter-fleet), whose agents write and
land its changes. Ideas and suggestions are very welcome. [CONTRIBUTING.md](./CONTRIBUTING.md) says how a change lands
here.

## License

Source-available under the Functional Source License 1.1 (FSL-1.1-ALv2). Each version converts to Apache License 2.0 two
years after it is made available. See [LICENSE](./LICENSE).
