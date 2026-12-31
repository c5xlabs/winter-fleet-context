# Fleet wire

This spoke owns the wire a daemon serves, from both ends: what a hub change may do to the wire a runner reaches across a
version-skewed deploy, and how every client reads a daemon's refusal or answer. The macro-shape hub is
[../system-shape.md](../system-shape.md). Every rule here follows the slot skeleton owned by
`winter-canon:/rule-shape.md` (`canon:rule-shape`).

## A hub change to the runner-reached wire is additive, or acknowledged (`bzh:fleet-wire-additive`)

**Rule.** A hub change to a route, request or response schema, or enum the runner reaches is additive to every supported
release's runner parse path (`bzh:released-surface-additive`, [./released-surfaces.md](./released-surfaces.md), owns
when a break is admitted). A hub reader must not require a fact payload key that deployed runners omit. Give the key a
default that preserves the meaning of its absence. A removed route or field keeps its old form beside the replacement,
the way `GET /api/fleet/queue/peek` (`src/winter_fleet/hub/api/fleet.py`) stays beside its matched `POST` counterpart.

**Why.** A deployment moves its hub onto a release before its runners, which follow at their own pace
(`docs/versioning.md`'s skew window), so an unacknowledged break reaches a live runner with nothing to catch it before
the fleet wedges.

**Detect.** `blizzard:compat` ([../../verification/blizzard.md](../../verification/blizzard.md)) is the mechanical check
— it holds the wire selection of `openapi/hub.openapi.json` to each supported release. A runner call reaching the hub
outside that surface selection is invisible to it.

**Do.** A new optional response field; a new route kept beside its replacement; and, when a new runner→hub call reaches
outside the declared surface, extending the wire selection in the same change. The reference shapes:

- **An optional response field.** `tenant_id` and `tenant_name` on `RunnerRegistrationResponse` and `RunnerIdentityView`
  (`src/winter_fleet/wire/runner.py`) are each optional and `None` by default, so a runner that does not know them
  parses the reply unchanged.
- **An optional request field whose absence means "unchanged".** `RunnerRegistrationRequest.projects` is optional:
  absent (`None`) keeps the declaration the hub holds, where `[]` serves none, so a runner that sends no `projects` key
  never erases its declaration. `RunnerRegistrationResponse.projects` is `None` from a hub that does not know projects.
- **A new refusal cause on the body the refusal already has.** A claim refused because the runner does not serve the
  chunk's project is the incompatible-claim `409` (`RouteClaimIncompatibleDenial`, `src/winter_fleet/wire/route.py`),
  which keeps its `detail`, now naming the project, and adds a `reason` (`ClaimDenialReason`, `capability` by default),
  so a runner that does not know `reason` reads it as the refusal it already handles.
- **A capability a runner opts into.** `QueuePeekRequest.repository_targets` (`src/winter_fleet/wire/queue.py`) defaults
  `false`, so a runner of an earlier release is never offered a chunk whose targets it would ignore; an opted-in peek's
  entry names `repository_targets`, and the claim echoes them (`RouteClaim.repository_targets`, `None` from an earlier
  runner), refused with the gained `ClaimDenialReason` `targets` on a mismatch.

- **A feature a runner declares.** `RunnerRegistrationRequest.features` lists what the runner implements beyond its
  harnesses, `[]` by default, so an earlier runner declares nothing and is offered no work that needs one. A new need
  adds a name to the list and one eligibility check, never a version comparison. Which work needs one is the domain
  model's ([../../domain/execution/acquisition.md](../../domain/execution/acquisition.md#shell-and-agent-eligibility)).

**Don't.** A response enum gaining a value that `bzh:open-response-vocabulary` does not make additive and no admitted
break covers.

**See also.** `bzh:open-response-vocabulary` ([./released-surfaces.md](./released-surfaces.md)) decides, per supported
release, whether a response enum gaining a value is additive — it owns how an open field and a declared-closed one
behave. `bzh:shared-kernel` ([../clean-architecture.md](../clean-architecture.md)): where a vocabulary type the wire
carries is defined.

## Protect runner-reached refusals (`bzh:fleet-wire-protected-refusals`)

**Rule.** Preserve the supported runner's interpretation of deliberate hub refusals, including released fields, their
types and meanings, and meaningful absence, when changing any runner-reached HTTP operation or its dependencies. Declare
refusal variants in OpenAPI and extend the wire selection when a runner reaches outside it. The developer contract in
`blizzard/docs/versioning.md` owns the problem representation and migration exceptions.

**Why.** A refusal drives runner lifecycle decisions just as a success drives work; a parseable but differently
classified refusal can strand or misroute a live runner during version skew.

**Scope.** Include non-fleet bootstrap, authentication, federation, proxy and archive calls, and refusals from shared
dependencies and delegated handlers. Framework validation and unrelated operations are not deliberate runner refusals.

**Detect.** Compare runner call sites and their refusal producers with declared operation/status/media/model variants;
check `blizzard:compat` and the runner-reach guards in `blizzard/tests/guards/`. A missing field, a changed type, or a
field emitted as null where the release omits it can break an older client even when a new client parses the body.

**Do.** Preserve a claim refusal's released representation as prescribed by `blizzard/docs/versioning.md`.

**Don't.** A host bootstrap refusal loses its released discriminator because its operation is outside `/api/fleet`.

**See also.** `bzh:fleet-wire-additive` above owns supported-release compatibility; `bzh:matrix-gaps`
([../../verification/blizzard/gaps.md](../../verification/blizzard/gaps.md)) records the baseline evidence limit.

## Read refusals by type (`bzh:clients-read-problem-types`)

**Rule.** A hub client — the hub CLI, the runner CLI, the runner's hub proxy, the board — reads a refusal through its
language's one problem-details reader and dispatches on `type`. It shows the operator the refusal's `detail`, or its
`title` when there is none. It never derives a refusal from the HTTP status or from prose. A hub refusal that any client
reads is a declared, registered problem, and so is a refusal of a runner's local API that a runner verb dispatches on; a
runner verb shows any other refusal of that API in the refusal's own words. `blizzard/docs/versioning.md` owns the
representation and the legacy fields.

**Why.** A client that matches status or text breaks when the hub rewords a refusal or reuses a status for a second
meaning, and cannot tell an unknown refusal from a known one.

**Scope.** Refusals the CLI verbs, the proxy and the board read. A response outcome that is not a refusal (`202`, `410`
on a deletion) keeps its status. The hub CLI retains legacy `detail.code` discrimination when `type` is absent; the
runner's hub adapter has no absent-type fallback. The runner CLI also retains `detail.code` discrimination for an
untyped flag-off refusal from an older host in `blizzard/src/winter_fleet/runner/cli/daemon.py`, showing the host's
words. Four retained old-hub exceptions use status when `type` is absent: the invariant-check `409` in
`blizzard/src/winter_fleet/cli/dev.py`, the `401` login hint and the `403` forbidden in
`blizzard/src/winter_fleet/hub/cli/context.py`, and the old-hub runner-add with no host ID in
`blizzard/src/winter_fleet/hub/cli/runner.py`. The invariant-check `409` also recognizes its known typed problem. Each
keeps its reasoned `cli-refusal-body-confined` suppression. `blizzard/docs/versioning.md` owns the released refusal
contract. A new caller or a new fallback stays forbidden. A route missing from an older host is not a refusal: the `404`
from a host too old to serve `/api/flags`, in `blizzard/src/winter_fleet/runner/cli/flag_gate.py`, keeps its own
reasoned suppression and is no fallback.

**Detect.** `cli-refusal-body-confined` (`blizzard:structural-gate`) fails a CLI-tree read of `resp.json()["detail"]`, a
status-code read of a response the function also passes to `refusal_of` or `daemon.refusal`, a status-code comparison on
a response assigned from a runner-local send (`daemon.send`, `daemon.send_to_host`, `daemon.client`), and a
`resp.json()` re-read inside an `if` that dispatches on either reading; search the client trees for a status map or any
other read of the refusal body outside the reader; compare each client-read refusal with the operation's declared
problem variants and its observation test.

**Do.** A verb that acts on one refusal compares the reader's `type` with the registered URN.

**Don't.** A verb keeps an `on_status` map, or tests whether `detail` contains a phrase.

## Decode a daemon's answer against its model (`bzh:clients-decode-answers`)

**Rule.** Every Python CLI tree reads a daemon's success answer only through its tree's wrapper over
`blizzard/src/winter_fleet/cli/answer.py::decode_answer`, validated against the route's served response model. For Rust,
use the generated role decoder from `projects/fleet-cli-core/codegen/` through `fleet_cli_core::Request::decode` for
each single JSON answer. The verb reads the typed value, never an indexed dict. `--json` prints the raw body the decoder
returns, not a dump of the model.

**Why.** A verb that indexes a raw body fails with a `KeyError` or `TypeError` traceback when the answer's shape skews
from what the verb expects. The decoder turns that into one sanitized line naming the operation and the daemon, and the
typed read makes a shape change a type error at build time.

**Scope.** The success answer of a hub or runner call that returns one JSON value. A refusal body belongs to
`bzh:clients-read-problem-types`. An NDJSON stream is printed line by line and never indexed, so it is not decoded.
Decoding never relaxes the model: a body the served model rejects is an unreadable answer, not a reason to loosen the
model.

**Detect.** `hub-cli-answer-decoded` (`blizzard:structural-gate`) fails any `.json()` call under
`blizzard/src/winter_fleet/hub/cli/`. It is a floor for that one tree: search the runner and dev CLI trees for a raw
`.json()` read of a success answer, and compare each decoded call's model with the route's declared response model. For
Rust, follow `projects/{hub,runner}-cli/bindings.json` to the role OpenAPI document, check that success projections use
`Answer.value` and only JSON output uses paired raw values. Run `fleet-cli:full` for schema drift and malformed-answer
comparisons.

**Do.** A verb gets the `(raw, value)` pair from the wrapper, prints `raw` under `--json`, and formats from `value`.

**Don't.** A verb indexes `resp.json()["rows"]`, or casts the body to a `TypedDict` that mirrors a wire model.

## Rust client homes

The Rust clients (`blizzard/projects/`) meet the client rules through shared seams, not per-verb code. A Rust verb uses
the home below; it never re-implements the rule beside it.

| Client rule                                                     | Rust home                                                                                    |
| --------------------------------------------------------------- | -------------------------------------------------------------------------------------------- |
| Decoding a config, host or exported document (JSON, TOML, YAML) | `fleet_cli_core::codec` (`decode`, `Document`); the host file through `fleet_cli_core::host` |
| Making an HTTP call to a daemon                                 | `fleet_cli_core::Client::with_transport`, then a `Port`'s `request` or `invoke`              |
| Reading a refusal (`bzh:clients-read-problem-types`)            | `fleet_cli_core::Problem` in `Failure::Refusal`; dispatch on its `kind`                      |
| The unreadable-answer line (`bzh:clients-decode-answers`)       | `Request::decode`, or `Port::unreadable` for an answer the decoder cannot judge              |
| Reading the clock, waiting, timing out                          | the `fleet_cli_core::clock::Clock` injected at the composition root                          |
| Cost and runner-connection display                              | `fleet_cli_domain::status`                                                                   |

`fleet-cli-domain` is a `no_std` crate on `alloc` holding the pure client policies and use cases and the ports they
call. CLI input, generated models, HTTP, files, time-zone conversion and output formatting stay in the adapters
(`fleet-cli-core` and the role CLIs).

## Known debt

Each is a site a rule above names as a violation, standing until a change brings it under the rule:

- **`artifact get` reads a refusal's status** (`bzh:clients-read-problem-types`). `_is_not_found`
  (`blizzard/src/winter_fleet/runner/cli/artifact.py`) takes a `404` status to mean the artifact is not found, and only
  then looks for the name in the staged set.
