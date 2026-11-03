#!/usr/bin/env bash
# README 3.8: package the chart, check what ships, and build a repo index.
set -euo pipefail
source "$(dirname "$0")/../lib/assert.sh"
source "$(dirname "$0")/../lib/helm.sh"
require_tools helm tar sha256sum

work="$(mktemp -d)"
trap 'rm -rf "$work" "$HELM_SANDBOX"' EXIT
mkdir -p "$work/a" "$work/b"

helm package "$CHART_DIR" -d "$work/a" >/dev/null
assert_eq "yes" "$([[ -f "$work/a/hello-web-0.1.0.tgz" ]] && echo yes || echo no)" "archive is named <name>-<version>.tgz"

listing="$(tar -tzf "$work/a/hello-web-0.1.0.tgz")"
assert_match 'hello-web/values.schema.json' "$listing" "the schema ships inside the chart"
if grep -q '^hello-web/tests/' <<<"$listing"; then t=shipped; else t=excluded; fi
assert_eq "excluded" "$t" ".helmignore keeps the unit tests out of the archive"

# Same sources and the same SOURCE_DATE_EPOCH give a byte-identical archive.
export SOURCE_DATE_EPOCH=1767225600
helm package "$CHART_DIR" -d "$work/a" >/dev/null
sleep 1
helm package "$CHART_DIR" -d "$work/b" >/dev/null
assert_eq "$(sha256sum < "$work/a/hello-web-0.1.0.tgz")" "$(sha256sum < "$work/b/hello-web-0.1.0.tgz")" \
  "packaging is reproducible"

helm repo index "$work/a"
index="$(cat "$work/a/index.yaml")"
assert_match 'hello-web:' "$index" "index.yaml lists the chart"
assert_match 'version: 0.1.0' "$index" "with its version"
assert_match 'digest: [a-f0-9]{64}' "$index" "and the archive's sha256 digest"

shown="$(helm show chart "$work/a/hello-web-0.1.0.tgz")"
assert_match 'appVersion: "?1.29' "$shown" "helm show chart reads metadata from the archive"

finish
