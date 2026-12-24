#!/usr/bin/env bash
# The quick static checks a change must pass before it is verified: Markdown format and lint, prose lint and
# the reference lint. .github/workflows/gate.yml runs them too, at the same tool versions.
#
# Reports only: it changes no file. Every check runs even after one fails, and the summary comes last.
#
# Invoke as `./scripts/check-build.sh`.
set -uo pipefail

cd "$(dirname "$0")/.." || exit 1
export NO_COLOR=1

total=0
failed=0
summary=""

# check <name> <how to fix it> <command...>
check() {
  local name="$1" fix="$2" output
  shift 2
  total=$((total + 1))
  if output="$("$@" 2>&1 </dev/null)"; then
    summary+="ok    $name"$'\n'
    return
  fi
  failed=$((failed + 1))
  summary+="FAIL  $name"$'\n'"      fix: $fix"$'\n'
  printf '\n==> %s failed; the end of its output:\n' "$name"
  tail -n 30 <<<"$output" | tail -c 1500
}

# The unresolved-module warnings a run outside a workspace prints would crowd out the failures.
reference_lint() {
  python3 scripts/lint-references.py --gate . | grep -v '"status": "warn"'
  return "${PIPESTATUS[0]}"
}

check "markdown format" "mise x dprint@0.55.2 -- dprint fmt" mise x dprint@0.55.2 -- dprint check
check "markdown lint" "mise x rumdl@0.2.54 -- rumdl check . --fix ; edit what remains" mise x rumdl@0.2.54 -- rumdl check .
check "prose lint" "reword the lines listed, then: mise x vale@3.22.0 -- vale --minAlertLevel=error --output=line ." \
  mise x vale@3.22.0 -- vale --minAlertLevel=error --output=line .
check "reference lint" "correct the references listed, then: python3 scripts/lint-references.py --gate ." \
  reference_lint

printf '\n==> check-build summary\n%s' "$summary"
if [ "$failed" -gt 0 ]; then
  echo "$failed of $total checks failed."
  exit 1
fi
echo "All $total checks passed."
