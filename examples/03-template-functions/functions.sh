#!/usr/bin/env bash
# README 2.4: the template functions and pipelines charts use most.
set -euo pipefail
source "$(dirname "$0")/../lib/assert.sh"
source "$(dirname "$0")/../lib/helm.sh"
require_tools helm

work="$(mktemp -d)"
trap 'rm -rf "$work" "$HELM_SANDBOX"' EXIT
new_chart "$work/fn" fn

cat > "$work/fn/values.yaml" <<'YAML'
port: 8080
name: web
tags: [blue, green]
production: false
zero: 0
greeting: "Hi from {{ .Release.Name }}"
nested:
  b: 2
  a: 1
YAML

cat > "$work/fn/templates/demo.yaml" <<'TPL'
apiVersion: v1
kind: ConfigMap
metadata:
  name: {{ .Release.Name }}-demo
data:
  quoted: {{ .Values.port | quote }}
  defaulted: {{ .Values.missing | default "fallback" | quote }}
  zeroDefault: {{ .Values.zero | default 5 | quote }}
  upper: {{ .Values.name | upper | quote }}
  joined: {{ .Values.tags | join "," | quote }}
  env: {{ ternary "prod" "dev" .Values.production | quote }}
  greeting: {{ tpl .Values.greeting . | quote }}
  nested: |
    {{- toYaml .Values.nested | nindent 4 }}
TPL

out="$(helm template rel "$work/fn")"
assert_match 'quoted: "8080"' "$out" "quote turns a number into a YAML string"
assert_match 'defaulted: "fallback"' "$out" "default fills a missing value"
assert_match 'zeroDefault: "5"' "$out" "default also replaces 0, false and empty strings"
assert_match 'upper: "WEB"' "$out" "pipelines pass the value as the last argument"
assert_match 'joined: "blue,green"' "$out" "join flattens a list"
assert_match 'env: "dev"' "$out" "ternary picks by a boolean"
assert_match 'greeting: "Hi from rel"' "$out" "tpl renders a template stored in a value"
assert_match $'nested: \\|\n    a: 1\n    b: 2' "$out" "toYaml sorts keys and nindent indents the block"

cat > "$work/fn/templates/required.yaml" <<'TPL'
{{- if .Values.strict }}
apiVersion: v1
kind: Secret
metadata:
  name: {{ .Release.Name }}-db
stringData:
  password: {{ required "dbPassword is required when strict is true" .Values.dbPassword | quote }}
{{- end }}
TPL

err="$(helm template rel "$work/fn" --set strict=true 2>&1 || true)"
assert_match 'dbPassword is required when strict is true' "$err" "required stops the render with your message"
assert_match 'password: "s3cret"' "$(helm template rel "$work/fn" --set strict=true --set dbPassword=s3cret)" "required passes the value through"

finish
