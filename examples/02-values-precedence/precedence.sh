#!/usr/bin/env bash
# README 2.3: how values.yaml, -f files and --set flags merge.
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
source "$here/../lib/assert.sh"
source "$here/../lib/helm.sh"
require_tools helm
trap 'rm -rf "$HELM_SANDBOX"' EXIT

deploy() { helm template demo "$CHART_DIR" --show-only templates/deployment.yaml "$@"; }
page() { helm template demo "$CHART_DIR" --show-only templates/configmap.yaml "$@"; }

assert_eq "  replicas: 2" "$(deploy | grep 'replicas:')" "chart default"
assert_eq "  replicas: 3" "$(deploy -f "$here/staging.yaml" | grep 'replicas:')" "-f file beats values.yaml"

both=(-f "$here/staging.yaml" -f "$here/canary.yaml")
assert_match '<h1>Canary</h1>' "$(page "${both[@]}")" "the later -f file wins on the same key"
assert_eq "  replicas: 3" "$(deploy "${both[@]}" | grep 'replicas:')" "keys the later file does not set survive"
assert_match 'track: canary' "$(deploy "${both[@]}")" "maps merge key by key"
assert_match 'cpu: 100m' "$(deploy "${both[@]}")" "nested override from staging.yaml"
assert_match 'memory: 32Mi' "$(deploy "${both[@]}")" "sibling keys from values.yaml are kept"

assert_eq "  replicas: 5" "$(deploy "${both[@]}" --set replicaCount=5 | grep 'replicas:')" "--set beats every file"

err="$(deploy --set image.tag=2 2>&1 || true)"
assert_match 'tag' "$err" "--set turns 2 into a number, and the schema rejects it"
assert_match 'image: "nginxinc/nginx-unprivileged:2"' "$(deploy --set-string image.tag=2)" "--set-string keeps it a string"

no_limits="$(deploy --set resources.limits=null)"
if grep -q 'limits:' <<<"$no_limits"; then found=yes; else found=no; fi
assert_eq "no" "$found" "null deletes a default key"

tol="$(deploy --set-json 'tolerations=[{"key":"dedicated","operator":"Exists","effect":"NoSchedule"}]')"
assert_match 'key: dedicated' "$tol" "--set-json sets a whole list in one flag"

lit="$(page --set-literal 'message=a,b=c')"
assert_match '<h1>a,b=c</h1>' "$lit" "--set-literal does not split on commas or equals signs"

finish
