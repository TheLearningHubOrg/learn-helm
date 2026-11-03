# shellcheck shell=bash
# Helpers shared by the example scripts. Source after assert.sh.
# Needs: helm (v4, or v3.18+). Chart checks also need the helm-unittest plugin.

CHART_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../charts/hello-web" && pwd)"
export CHART_DIR

# Keep every example away from the user's real repo list and cache. The data
# home (where plugins live) is left alone so helm-unittest stays visible.
HELM_SANDBOX="$(mktemp -d)"
export HELM_CONFIG_HOME="$HELM_SANDBOX/config"
export HELM_CACHE_HOME="$HELM_SANDBOX/cache"

require_tools() {
  local tool
  for tool in "$@"; do
    if ! command -v "$tool" >/dev/null 2>&1; then
      echo "  missing tool: $tool (or run everything in Docker: docker build --target test .)"
      exit 1
    fi
  done
}

# new_chart <dir> <name>: the smallest valid chart, for scratch experiments.
new_chart() {
  mkdir -p "$1/templates"
  printf 'apiVersion: v2\nname: %s\nversion: 0.1.0\n' "$2" > "$1/Chart.yaml"
  : > "$1/values.yaml"
}

# kinds: read rendered YAML on stdin, print the kinds in order on one line.
kinds() {
  grep -E '^kind: ' | awk '{print $2}' | paste -sd' ' -
}
