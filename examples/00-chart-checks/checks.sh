#!/usr/bin/env bash
# README 3.6 and 3.7: lint, unit-test and schema-validate the starter chart.
set -euo pipefail
source "$(dirname "$0")/../lib/assert.sh"
source "$(dirname "$0")/../lib/helm.sh"
require_tools helm
trap 'rm -rf "$HELM_SANDBOX"' EXIT

out="$(helm lint --strict "$CHART_DIR" 2>&1)"
assert_match '1 chart\(s\) linted, 0 chart\(s\) failed' "$out" "helm lint --strict passes with defaults"

out="$(helm lint --strict "$CHART_DIR" \
  --set autoscaling.enabled=true \
  --set httpRoute.enabled=true \
  --set 'httpRoute.parentRefs[0].name=shared-gateway' 2>&1)"
assert_match '0 chart\(s\) failed' "$out" "helm lint passes with every optional resource on"

if helm unittest --help >/dev/null 2>&1; then
  out="$(helm unittest --color=never "$CHART_DIR" 2>&1)" || true
  assert_match 'Tests:[[:space:]]+[0-9]+ passed' "$out" "helm-unittest suites report passes"
  if [[ "$out" =~ [0-9]+\ failed ]]; then
    printf '%s\n' "$out"
    assert_eq "no failures" "failures" "helm-unittest has no failing tests"
  fi
else
  assert_eq "installed" "missing" "helm-unittest plugin (helm plugin install https://github.com/helm-unittest/helm-unittest.git --verify=false)"
fi

if command -v kubeconform >/dev/null 2>&1; then
  out="$(helm template demo "$CHART_DIR" \
    --set autoscaling.enabled=true \
    --set httpRoute.enabled=true \
    --set 'httpRoute.parentRefs[0].name=shared-gateway' \
    | kubeconform -strict -summary \
        -schema-location default \
        -schema-location 'https://raw.githubusercontent.com/datreeio/CRDs-catalog/main/{{.Group}}/{{.ResourceKind}}_{{.ResourceAPIVersion}}.json' 2>&1)"
  assert_match 'Invalid: 0, Errors: 0' "$out" "rendered manifests match the Kubernetes and Gateway API schemas"
else
  echo "  skip kubeconform not installed (CI and the Docker test stage run it)"
fi

finish
