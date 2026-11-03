#!/usr/bin/env bash
# README 3.2 and 3.3: an umbrella chart that uses hello-web twice via aliases.
set -euo pipefail
source "$(dirname "$0")/../lib/assert.sh"
source "$(dirname "$0")/../lib/helm.sh"
require_tools helm

work="$(mktemp -d)"
trap 'rm -rf "$work" "$HELM_SANDBOX"' EXIT
mkdir -p "$work/shop/templates"

cat > "$work/shop/Chart.yaml" <<YAML
apiVersion: v2
name: shop
version: 1.0.0
dependencies:
  - name: hello-web
    version: "~0.1.0"
    repository: "file://$CHART_DIR"
    alias: storefront
    condition: storefront.enabled
  - name: hello-web
    version: "~0.1.0"
    repository: "file://$CHART_DIR"
    alias: admin
    condition: admin.enabled
YAML

cat > "$work/shop/values.yaml" <<'YAML'
storefront:
  enabled: true
  message: "Welcome to the shop"
  replicaCount: 3
admin:
  enabled: false
  message: "Staff only"
  replicaCount: 1
YAML

out="$(helm dependency update "$work/shop" 2>&1)"
assert_match 'Saving 2 charts' "$out" "dependency update vendors both aliases"
assert_eq "yes" "$([[ -f "$work/shop/Chart.lock" ]] && echo yes || echo no)" "Chart.lock records the resolved versions"
assert_match 'hello-web-0.1.0.tgz' "$(ls "$work/shop/charts")" "the subchart archive lands in charts/"

r="$(helm template shop "$work/shop" --skip-tests)"
assert_match 'name: shop-storefront' "$r" "an alias becomes the subchart's .Chart.Name"
assert_match '<h1>Welcome to the shop</h1>' "$r" "parent values under the alias key reach the subchart"
if grep -q 'shop-admin' <<<"$r"; then admin=rendered; else admin=skipped; fi
assert_eq "skipped" "$admin" "condition: admin.enabled=false skips the whole subchart"

r2="$(helm template shop "$work/shop" --skip-tests --set admin.enabled=true)"
assert_match 'name: shop-admin' "$r2" "flipping the condition renders the second copy"

err="$(helm template shop "$work/shop" --set storefront.replicaCount=0 2>&1 || true)"
assert_match 'replicaCount' "$err" "the subchart's values.schema.json still guards its values"

finish
