#!/usr/bin/env bash
# README 2.5 and 2.6: range, with, the $ root variable and whitespace control.
set -euo pipefail
source "$(dirname "$0")/../lib/assert.sh"
source "$(dirname "$0")/../lib/helm.sh"
require_tools helm

work="$(mktemp -d)"
trap 'rm -rf "$work" "$HELM_SANDBOX"' EXIT
new_chart "$work/flow" flow

cat > "$work/flow/values.yaml" <<'YAML'
ports:
  metrics: 9090
  http: 8080
labels:
  team: payments
YAML

cat > "$work/flow/templates/services.yaml" <<'TPL'
{{- range $name, $port := .Values.ports }}
---
apiVersion: v1
kind: Service
metadata:
  name: {{ $.Release.Name }}-{{ $name }}
  {{- with $.Values.labels }}
  labels:
    {{- toYaml . | nindent 4 }}
  {{- end }}
spec:
  ports:
    - port: {{ $port }}
{{- end }}
TPL

out="$(helm template shop "$work/flow")"
names="$(grep -E '^  name: ' <<<"$out" | awk '{print $2}' | paste -sd' ' -)"
assert_eq "shop-http shop-metrics" "$names" "range over a map visits keys in sorted order"
assert_match 'team: payments' "$out" "\$ reaches the root context inside range and with"

cat > "$work/flow/templates/broken.yaml" <<'TPL'
{{- with .Values.labels }}
apiVersion: v1
kind: ConfigMap
metadata:
  name: {{ .Release.Name }}-broken
{{- end }}
TPL
err="$(helm template shop "$work/flow" 2>&1 | tr '\n' ' ' || true)"
assert_match 'at <\.Release\.Name>: +nil pointer' "$err" "inside with, the dot is the value, not the root"
rm "$work/flow/templates/broken.yaml"

cat > "$work/flow/templates/loose.yaml" <<'TPL'
apiVersion: v1
kind: ConfigMap
metadata:
  name: loose
data:
  {{ if true }}
  enabled: "yes"
  {{ end }}
TPL
cat > "$work/flow/templates/tight.yaml" <<'TPL'
apiVersion: v1
kind: ConfigMap
metadata:
  name: tight
data:
  {{- if true }}
  enabled: "yes"
  {{- end }}
TPL
blank_lines() { awk '/^data:/{f=1;next} f && /^[[:space:]]*$/{n++} END{print n+0}'; }
loose="$(helm template shop "$work/flow" --show-only templates/loose.yaml)"
tight="$(helm template shop "$work/flow" --show-only templates/tight.yaml)"
assert_eq "2" "$(blank_lines <<<"$loose")" "{{ if }} without dashes leaves two blank lines behind"
assert_eq "0" "$(blank_lines <<<"$tight")" "{{- trims the whitespace before each action"
assert_match $'data:\n  enabled: "yes"' "$tight" "the tight version is clean YAML"

finish
