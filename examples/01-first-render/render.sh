#!/usr/bin/env bash
# README 1.6 and 1.8: render the starter chart locally, no cluster needed.
set -euo pipefail
source "$(dirname "$0")/../lib/assert.sh"
source "$(dirname "$0")/../lib/helm.sh"
require_tools helm
trap 'rm -rf "$HELM_SANDBOX"' EXIT

# --skip-tests drops the test-hook Pod; the rest is what `helm install` applies.
out="$(helm template demo "$CHART_DIR" --namespace web --skip-tests)"
assert_eq "ServiceAccount ConfigMap Service Deployment" "$(kinds <<<"$out")" \
  "objects come out in Helm's install order"
assert_match 'name: demo-hello-web' "$out" "names are <release>-<chart>"
assert_match 'namespace web' "$out" "the release namespace reaches the templates"

all="$(helm template demo "$CHART_DIR")"
assert_match '"helm.sh/hook": test' "$all" "without --skip-tests the test Pod is rendered too"

svc="$(helm template hello-web "$CHART_DIR" --show-only templates/service.yaml)"
assert_match 'name: hello-web$' "$(grep -m1 '  name:' <<<"$svc")" \
  "release name that contains the chart name is not doubled"

notes="$(helm template demo "$CHART_DIR" --show-only templates/deployment.yaml \
  --set replicaCount=4 | grep 'replicas:')"
assert_eq "  replicas: 4" "$notes" "--set overrides a default value"

finish
