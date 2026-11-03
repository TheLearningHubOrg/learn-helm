# Learn Helm ⎈

<div align="center">

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![Helm Version](https://img.shields.io/badge/Helm-4.3+-0F1689.svg?logo=helm)](https://helm.sh)
[![CI](https://github.com/TheLearningHubOrg/learn-helm/actions/workflows/ci.yml/badge.svg)](https://github.com/TheLearningHubOrg/learn-helm/actions/workflows/ci.yml)
[![Release](https://img.shields.io/github/v/release/TheLearningHubOrg/learn-helm)](https://github.com/TheLearningHubOrg/learn-helm/releases)
[![Kubernetes](https://img.shields.io/badge/Kubernetes-1.34--1.37-326CE5.svg?logo=kubernetes)](https://kubernetes.io/releases/)
[![Examples](https://img.shields.io/badge/Examples-Helm%20charts%20%2B%20YAML%20tests-purple.svg)](https://github.com/TheLearningHubOrg/learn-helm/tree/main/charts/hello-web)

**From your first `helm install` to staff-level Helm 4 chart design, release engineering and platform operations.**  
Charts, releases and repositories; Go templates and values; schemas, dependencies, library charts and testing; hooks, server-side apply and rollbacks; OCI distribution and signing; GitOps at scale.  
Examples are Helm charts, helm-unittest YAML suites and Bash checks, the tools Helm work is actually done in.

[Getting Started](#1-stage-1-foundations-charts-releases--the-helm-cli) • [Templates & Values](#2-stage-2-templates--values) • [Chart Development](#3-stage-3-chart-development-schemas-dependencies-testing--packaging) • [Release Lifecycle](#4-stage-4-release-lifecycle-hooks-upgrades-rollbacks--server-side-apply) • [Distribution](#5-stage-5-distribution--supply-chain-oci-registries-signing--secrets) • [At Scale](#6-stage-6-helm-at-scale-gitops-multi-environment-delivery--troubleshooting) • [Interview Prep](#7-stage-7-staff-helm-platform-engineer-interview-handbook--cheatsheet)

<br/>

<a href="https://www.buymeacoffee.com/manthanank">
  <img src="public/bmc-button.svg" alt="Buy Me A Coffee" width="180">
</a>

</div>

---

## 🗺️ 7-Stage Pedagogical Roadmap

```mermaid
flowchart LR
    S1["Stage 1: Foundations"] --> S2["Stage 2: Templates & Values"]
    S2 --> S3["Stage 3: Chart Development"]
    S3 --> S4["Stage 4: Release Lifecycle"]
    S4 --> S5["Stage 5: Distribution & Supply Chain"]
    S5 --> S6["Stage 6: Helm at Scale"]
    S6 --> M["Masterclasses M1-M5"]
    M --> S7["Stage 7: Staff Interview Handbook"]
```

| Stage | Focus Domain | Core Concepts & Engineering Outcomes |
| :--- | :--- | :--- |
| **Stage 1** | **Foundations: Charts, Releases & the Helm CLI** | `helm install/upgrade/rollback/uninstall`, release Secrets (`sh.helm.release.v1.*`), `helm repo add`, `oci://` references, `helm get manifest/values`, revision history. Outcome: install, inspect and roll back the starter chart on a kind cluster. |
| **Stage 2** | **Templates & Values** | The render pipeline, `.Release/.Chart/.Values/.Capabilities/.Files`, `-f` and `--set*` precedence, Sprig pipelines (`default`, `required`, `toYaml`, `nindent`, `tpl`), `if/with/range`, `$`, whitespace control, `define`/`include`. Outcome: write and debug templates with `helm template`. |
| **Stage 3** | **Chart Development: Schemas, Dependencies, Testing & Packaging** | `values.schema.json`, `Chart.lock`, `condition`/`alias`/`import-values`, globals, library charts, `helm test`, helm-unittest, `helm lint --strict`, kubeconform, `helm package`, `.helmignore`, `helm repo index`. Outcome: a validated, unit-tested, packaged chart in a static repository. |
| **Stage 4** | **Release Lifecycle: Hooks, Upgrades, Rollbacks & Server-Side Apply** | Hook weights and delete policies, three-way merge versus server-side apply, `--wait=watcher` (kstatus), `--rollback-on-failure`, `lookup`, CRD handling, `--take-ownership`. Outcome: zero-downtime upgrades and safe migrations. |
| **Stage 5** | **Distribution & Supply Chain: OCI Registries, Signing & Secrets** | `helm push`, `helm registry login`, digest pinning, provenance files, cosign signatures, SBOMs, RBAC for Helm users, secrets with External Secrets and SOPS. Outcome: a signed chart in a private OCI registry. |
| **Stage 6** | **Helm at Scale: GitOps, Multi-Environment Delivery & Troubleshooting** | Argo CD and Flux with Helm, helmfile, per-environment values, post-renderer plugins, drift detection, stuck releases, large-release performance. Outcome: run hundreds of releases across clusters. |
| **Masterclasses** | **Helm 4 plugins, server-side apply internals, library-chart platforms, the Go SDK, flagship blueprint** | Wasm plugin runtime, kstatus readiness, a shared library chart for many teams, embedding Helm in Go tools, an end-to-end signed GitOps platform release. |
| **Stage 7** | **Staff Interview Handbook** | 40+ interview Q&As across concepts, internals, architecture and production scenarios, plus a one-page cheatsheet. |

---

## 🆕 Helm Versions, What's New & Migration

### V.1 Release Timeline

```mermaid
timeline
    title Helm releases that matter for this guide
    section Helm 3.0 (Nov 2019)
      Tiller removed : client-only, release data stored as Secrets in the release namespace
    section Helm 3.8 (Jan 2022)
      OCI support GA : charts pushed to and installed from container registries
    section Helm 4.0 (Nov 2025)
      Major release : server-side apply, kstatus waiting, Wasm plugins, post-renderer plugins
    section Helm 4.2 (May 2026)
      Kubernetes 1.36 clients : mustToToml, deprecated notes flags on helm template
    section Helm 4.3 (Sep 2026)
      Current stable line : duration functions, SOURCE_DATE_EPOCH archives, rollback --description
    section Helm 3.22 (Sep 2026)
      Last Helm 3 minor : security fixes only until 10 Feb 2027
```

Helm ships a minor release roughly every four months, with patch releases on a monthly cadence in between. The Helm 4 line is the only one that receives new features. Helm 3 gets security fixes until **10 February 2027** and nothing after that, so plan the move now if you have not made it.

### V.2 Compatibility Matrix

Each Helm minor is compiled against one Kubernetes client-go minor. Helm's version-skew policy supports that Kubernetes version and the three before it (n-3).

| Helm | Released | Supported until | Built against Kubernetes | Kubernetes clusters supported | Notes |
| --- | --- | --- | --- | --- | --- |
| 4.3.x | Sep 2026 (4.3.1 Oct 2026) | Next minor (4.4.0 planned Jan 2027) | 1.37 | 1.34 - 1.37 | Current stable. Used by this guide, CI and the Docker image. |
| 4.2.x | May 2026 | Superseded by 4.3 | 1.36 | 1.33 - 1.36 | `mustToToml`, `--dry-run=server` honours `generateName`. |
| 4.1.x | Jan 2026 | Superseded | 1.35 | 1.32 - 1.35 | Explicit `--wait` strategies, `helm repo list --no-headers`. |
| 4.0.x | Nov 2025 | Superseded | 1.34 | 1.31 - 1.34 | First Helm 4 release. |
| 3.22.x | Sep 2026 | Security fixes until 10 Feb 2027 | 1.37 | 1.34 - 1.37 | Final Helm 3 minor: Kubernetes client update only. |

Chart compatibility is simpler: charts with `apiVersion: v2` (every chart written for Helm 3) install and upgrade with Helm 4 unchanged. A new chart API, `v3`, is being developed for Helm 4 but is not the default; write `apiVersion: v2` until it ships as stable.

### V.3 What's New in Helm 4

#### Server-side apply is the default for new releases

Helm 3 computed a three-way merge patch on the client (old manifest, live object, new manifest). Helm 4 sends the full desired object and lets the API server merge it, recording Helm as a field manager. Fields that other controllers own (an HPA's `replicas`, a mutating webhook's sidecar) stop being overwritten by accident.

```bash
# Helm 3: client-side three-way merge, no field ownership
helm upgrade --install web charts/hello-web

# Helm 4: server-side apply on new installs; upgrades keep the release's previous method ("auto")
helm upgrade --install web charts/hello-web
helm upgrade web charts/hello-web --server-side=true      # opt an old Helm 3 release in
helm upgrade web charts/hello-web --force-conflicts       # take ownership of conflicting fields
```

#### Waiting uses kstatus, and the strategy is explicit

`--wait` now accepts a strategy. `watcher` uses kstatus to read the status conditions of every resource, including custom resources that follow the kstatus conventions. `legacy` is the Helm 3 polling logic. When you omit the flag, Helm waits only for hooks (`hookOnly`).

```bash
# Helm 3
helm upgrade web charts/hello-web --wait --timeout 5m

# Helm 4: same command means --wait=watcher; be explicit in scripts
helm upgrade web charts/hello-web --wait=watcher --timeout 5m
```

#### Renamed flags

```bash
# Helm 3
helm upgrade web charts/hello-web --atomic --force

# Helm 4 (old names still work and print a deprecation warning)
helm upgrade web charts/hello-web --rollback-on-failure --force-replace
```

#### Post-renderers are plugins

`--post-renderer` used to take a path to any executable. In Helm 4 it takes the name of an installed post-renderer plugin, which makes post-rendering explicit and auditable.

```bash
# Helm 3
helm install web charts/hello-web --post-renderer ./kustomize-wrapper.sh

# Helm 4: package the wrapper as a plugin of type postrenderer, then reference it by name
helm plugin install ./plugins/kustomize-postrenderer
helm install web charts/hello-web --post-renderer kustomize-postrenderer
```

#### A new plugin system, with optional WebAssembly plugins

Plugins declare a type (CLI, getter, post-renderer) in `plugin.yaml`. Classic subprocess plugins keep working; Wasm plugins run sandboxed inside Helm. `helm plugin install` verifies signatures by default, so installing an unsigned plugin from a git URL needs `--verify=false`.

#### Reproducible chart archives

`helm package` produces byte-identical archives from identical inputs, and Helm 4.3 honours `SOURCE_DATE_EPOCH` for the file timestamps. The starter's [`examples/06-package-and-index/package.sh`](examples/06-package-and-index/package.sh) proves it by packaging twice and comparing SHA-256 sums.

#### Smaller items

- `helm registry login` accepts a host name only, not a URL with a path.
- Logging moved to Go's `slog`, so SDK users can plug Helm into their own structured logger.
- Local content-addressed caching of charts.
- Values can be split across multiple YAML documents.
- 4.2 added `mustToToml`; 4.3 added duration template functions, `helm rollback --description`, and an ownership check so `helm uninstall` only deletes objects the release actually owns.

### V.4 Migration Guide (Helm 3 → Helm 4)

```bash
# 1. Install Helm 4 next to Helm 3 and compare renders before switching.
curl -fsSL -o get-helm-4 https://raw.githubusercontent.com/helm/helm/main/scripts/get-helm-4
less get-helm-4                     # read installers before you run them
bash get-helm-4
helm version                        # v4.3.x

# 2. Your existing releases are readable as-is: same storage format, same Secrets.
helm list --all-namespaces

# 3. Render every chart with both versions and diff the output ("helm3" is the old binary, renamed).
helm3 template web charts/hello-web -f prod.yaml > /tmp/v3.yaml
helm  template web charts/hello-web -f prod.yaml > /tmp/v4.yaml
diff -u /tmp/v3.yaml /tmp/v4.yaml

# 4. Replace renamed flags in scripts and CI.
grep -rnE -- '--atomic|--force( |$)|--post-renderer [./]' .github scripts Makefile

# 5. Re-install plugins (git sources need --verify=false) and convert post-renderer scripts to plugins.
helm plugin install https://github.com/helm-unittest/helm-unittest.git --verify=false

# 6. Upgrade one low-risk release first. Upgrades of Helm 3 releases keep client-side apply
#    ("--server-side=auto"); opt in to server-side apply deliberately, one release at a time.
helm upgrade web charts/hello-web --server-side=true --wait=watcher
```

### V.5 Deprecations & Breaking Changes

| Version | Deprecated / removed | Replacement | What breaks and how to fix it |
| --- | --- | --- | --- |
| 4.0 | `--atomic` | `--rollback-on-failure` | Still works with a warning. Rename it before a future major removes it. |
| 4.0 | `--force` | `--force-replace` | Same behaviour (delete and recreate). Rename in scripts. |
| 4.0 | `--post-renderer <executable path>` | `--post-renderer <plugin name>` | Error: no plugin by that name. Wrap the script in a post-renderer plugin. |
| 4.0 | `helm registry login <url with path>` | `helm registry login <host>` | Login fails. Pass only the registry host. |
| 4.0 | `--wait=true` / `--wait=false` | `--wait=watcher` / `--wait=hookOnly` | Boolean values print a deprecation warning. |
| 4.0 | Go SDK `helm.sh/helm/v3/...` | `helm.sh/helm/v4/...` | Import paths and several SDK types changed. Update imports and recompile. |
| 4.0 | Unsigned plugin install | `--verify=false`, or install a signed archive | `helm plugin install <git url>` fails signature verification. |
| 4.2 | `--hide-notes`, `--render-subchart-notes` on `helm template` | none (they never had an effect there) | Warning only; remove the flags. Slated for removal in Helm 5. |
| 3.x | Helm 3 line | Helm 4 | No fixes at all after 10 Feb 2027. |

---

## 📋 Table of Contents

- [🆕 Helm Versions, What's New & Migration](#-helm-versions-whats-new--migration)
- [1. Stage 1: Foundations: Charts, Releases & the Helm CLI](#1-stage-1-foundations-charts-releases--the-helm-cli)
  - [1.1 What Helm Is and the Problem It Solves](#11-what-helm-is-and-the-problem-it-solves)
  - [1.2 Architecture: a Client That Stores Releases in the Cluster](#12-architecture-a-client-that-stores-releases-in-the-cluster)
  - [1.3 Installing Helm 4 and a Local Cluster](#13-installing-helm-4-and-a-local-cluster)
  - [1.4 Core Vocabulary: Chart, Release, Revision, Repository](#14-core-vocabulary-chart-release-revision-repository)
  - [1.5 Finding and Installing Charts: Repositories and OCI Registries](#15-finding-and-installing-charts-repositories-and-oci-registries)
  - [1.6 The Starter Chart, File by File](#16-the-starter-chart-file-by-file)
  - [1.7 Line by Line: Chart.yaml and values.yaml](#17-line-by-line-chartyaml-and-valuesyaml)
  - [1.8 First Install, Upgrade, Rollback and Uninstall](#18-first-install-upgrade-rollback-and-uninstall)
  - [1.9 Inspecting Releases: list, status, get and history](#19-inspecting-releases-list-status-get-and-history)
  - [1.10 Pitfalls](#110-pitfalls)
  - [1.11 Best Practices](#111-best-practices)
  - [1.12 Hands-on Exercise](#112-hands-on-exercise)
- [2. Stage 2: Templates & Values](#2-stage-2-templates--values)
  - [2.1 The Rendering Pipeline](#21-the-rendering-pipeline)
  - [2.2 Built-in Objects](#22-built-in-objects)
  - [2.3 Values: Files, Flags and Precedence](#23-values-files-flags-and-precedence)
  - [2.4 Functions and Pipelines](#24-functions-and-pipelines)
  - [2.5 Flow Control: if, with and range](#25-flow-control-if-with-and-range)
  - [2.6 Variables and Scope](#26-variables-and-scope)
  - [2.7 Named Templates and _helpers.tpl](#27-named-templates-and-_helperstpl)
  - [2.8 Working with Files Inside a Chart](#28-working-with-files-inside-a-chart)
  - [2.9 NOTES.txt and Debugging Renders](#29-notestxt-and-debugging-renders)
  - [2.10 Pitfalls](#210-pitfalls)
  - [2.11 Best Practices](#211-best-practices)
  - [2.12 Hands-on Exercise](#212-hands-on-exercise)
- [3. Stage 3: Chart Development: Schemas, Dependencies, Testing & Packaging](#3-stage-3-chart-development-schemas-dependencies-testing--packaging)
  - [3.1 Chart.yaml in Depth](#31-chartyaml-in-depth)
  - [3.2 Validating Values with values.schema.json](#32-validating-values-with-valuesschemajson)
  - [3.3 Dependencies: Chart.yaml, Chart.lock and charts/](#33-dependencies-chartyaml-chartlock-and-charts)
  - [3.4 Subchart Values, Globals and import-values](#34-subchart-values-globals-and-import-values)
  - [3.5 Library Charts](#35-library-charts)
  - [3.6 Chart Tests with helm test](#36-chart-tests-with-helm-test)
  - [3.7 Unit Testing with helm-unittest](#37-unit-testing-with-helm-unittest)
  - [3.8 Linting and Schema Validation in CI](#38-linting-and-schema-validation-in-ci)
  - [3.9 Packaging, Versioning and Chart Repositories](#39-packaging-versioning-and-chart-repositories)
  - [3.10 Pitfalls](#310-pitfalls)
  - [3.11 Best Practices](#311-best-practices)
  - [3.12 Hands-on Exercise](#312-hands-on-exercise)
- [4. Stage 4: Release Lifecycle: Hooks, Upgrades, Rollbacks & Server-Side Apply](#4-stage-4-release-lifecycle-hooks-upgrades-rollbacks--server-side-apply)
- [5. Stage 5: Distribution & Supply Chain: OCI Registries, Signing & Secrets](#5-stage-5-distribution--supply-chain-oci-registries-signing--secrets)
- [6. Stage 6: Helm at Scale: GitOps, Multi-Environment Delivery & Troubleshooting](#6-stage-6-helm-at-scale-gitops-multi-environment-delivery--troubleshooting)
- [M1. Masterclass: Helm 4 Plugins: CLI, Getter, Post-Renderer and WebAssembly](#m1-masterclass-helm-4-plugins-cli-getter-post-renderer-and-webassembly)
- [M2. Masterclass: Server-Side Apply, Field Ownership and kstatus Readiness](#m2-masterclass-server-side-apply-field-ownership-and-kstatus-readiness)
- [M3. Masterclass: A Library-Chart Platform for Many Teams](#m3-masterclass-a-library-chart-platform-for-many-teams)
- [M4. Masterclass: The Helm Go SDK](#m4-masterclass-the-helm-go-sdk)
- [M5. Masterclass: Flagship Blueprint: A Signed, GitOps-Delivered Platform Release](#m5-masterclass-flagship-blueprint-a-signed-gitops-delivered-platform-release)
- [7. Stage 7: Staff Helm Platform Engineer Interview Handbook & Cheatsheet](#7-stage-7-staff-helm-platform-engineer-interview-handbook--cheatsheet)
  - [7.5 Staff Cheatsheet](#75-staff-cheatsheet)
- [🧪 Example Projects](#-example-projects)
- [📝 Cheat Sheets](#-cheat-sheets)
- [📚 Resources](#-resources)
- [🤝 Contributing](#-contributing)
- [📄 License](#-license)
- [🙏 Acknowledgments](#-acknowledgments)
- [🌐 Connect with me](#-connect-with-me)
- [☕ Support](#-support)

---

## 1. Stage 1: Foundations: Charts, Releases & the Helm CLI

This stage explains what Helm adds on top of plain Kubernetes manifests, how a release is stored, and the commands you use every day. You need a working `kubectl` and basic familiarity with Deployments and Services. By the end you can install the starter chart on a local kind cluster, change it, inspect what Helm did, and roll it back.

```mermaid
flowchart LR
    C["Chart: templates + values.yaml"] --> R["helm renders manifests"]
    V["Your values: -f / --set"] --> R
    R --> A["API server applies objects"]
    A --> S["Release record: Secret sh.helm.release.v1.NAME.vN"]
    S --> H["helm status / history / rollback"]
```

### 1.1 What Helm Is and the Problem It Solves

A real application on Kubernetes is a dozen or more objects: a Deployment, a Service, a ServiceAccount, a ConfigMap, perhaps an HPA, a PodDisruptionBudget and an HTTPRoute. Applying them with `kubectl apply -f` works once. It gets hard when you need the same set in three environments with different replica counts, when you want to know exactly which objects belong to "the payments app, version 4", or when an upgrade goes wrong and you want the previous state back.

Helm solves three problems at once:

1. **Parameterisation.** A chart is a set of manifest templates plus default values. You install it with your own values instead of copying and editing YAML.
2. **Packaging and distribution.** A chart is versioned and published as a `.tgz` archive to an HTTP repository or an OCI registry, so other teams install it by name and version.
3. **Release management.** Each install becomes a named *release* with numbered *revisions*. Helm knows which objects belong to it, can show what changed, roll back to any earlier revision, and delete everything it created.

| Approach | Parameterisation | Versioned package | Knows what it installed | Rollback | Best fit |
| --- | --- | --- | --- | --- | --- |
| `kubectl apply -f` | None (copy and edit YAML) | No | No, apart from `--prune` with labels | Re-apply old files from git | One-off objects, learning |
| Kustomize (`kubectl apply -k`) | Overlays and patches, no logic | No (git refs only) | No | Re-apply an old commit | Your own apps, small per-env differences |
| Helm | Go templates with values, conditionals and loops | Yes: `.tgz` in a repo or OCI registry | Yes: release records with every revision | `helm rollback NAME REV` | Software other people install, many configurable options |
| Helm + GitOps (Argo CD, Flux) | Helm values in git | Yes | Yes (in the controller) | Revert a commit | Production fleets (Stage 6) |

Helm is not a replacement for Kustomize; the two compose. Helm 4 runs Kustomize-style patches through a post-renderer plugin (Stage 6), and both Argo CD and Flux render Helm charts natively.

### 1.2 Architecture: a Client That Stores Releases in the Cluster

Helm is a single Go binary. Since Helm 3 there is no server component (Helm 2's in-cluster Tiller was removed in 2019). Helm talks to the API server with your kubeconfig credentials, so it can do exactly what your user or service account is allowed to do and nothing more.

The release history lives in the cluster, in the release's namespace. By default each revision is one Secret of type `helm.sh/release.v1`, named `sh.helm.release.v1.<release>.v<revision>`, labelled `owner=helm`, `name=<release>`, `status=<status>` and `version=<revision>`. The Secret holds a gzipped, base64-encoded JSON record containing the chart, the user-supplied values, the rendered manifest, hooks and status.

```mermaid
sequenceDiagram
    participant U as You
    participant H as helm CLI
    participant K as Kube API server
    participant S as Release Secret
    U->>H: helm install demo charts/hello-web -f prod.yaml
    H->>H: load chart, merge values, validate schema, render
    H->>K: dry-run style checks against OpenAPI and capabilities
    H->>S: create sh.helm.release.v1.demo.v1 (status pending-install)
    H->>K: apply rendered objects in install order
    H->>K: wait for hooks (and resources with --wait)
    H->>S: update status to deployed
    H-->>U: print NOTES.txt
```

```bash
# The release record is an ordinary Secret you can inspect.
kubectl get secrets -n web -l owner=helm
# NAME                         TYPE                 DATA   AGE
# sh.helm.release.v1.demo.v1   helm.sh/release.v1   1      2m

# Decode it: base64 (Secret encoding), base64 again (Helm's encoding), gunzip, JSON.
kubectl get secret sh.helm.release.v1.demo.v1 -n web -o jsonpath='{.data.release}' \
  | base64 -d | base64 -d | gunzip | jq '{name, version, status: .info.status, chart: .chart.metadata.version}'
```

| Storage driver | `HELM_DRIVER` value | Where revisions live | When to use |
| --- | --- | --- | --- |
| Secret (default) | `secret` | One Secret per revision in the release namespace | Almost always. Secrets are where RBAC and encryption at rest are applied. |
| ConfigMap | `configmap` | One ConfigMap per revision | Only if your policy forbids Helm from writing Secrets. Values become readable to anyone who can read ConfigMaps. |
| SQL | `sql` | A PostgreSQL table (`HELM_DRIVER_SQL_CONNECTION_STRING`) | Very large releases that exceed the 1 MiB object size limit. |
| Memory | `memory` | Process memory only | Tests and SDK use. Nothing persists. |

Two consequences matter in production. First, a release record contains your values, so anyone who can read Secrets in the namespace can read them. Second, a Secret is limited to about 1 MiB; a chart with huge embedded files can fail with `Secret "sh.helm.release.v1..." is invalid: data: Too long`.

### 1.3 Installing Helm 4 and a Local Cluster

Install the current stable Helm 4 release with your platform's package manager, or download the binary and check its SHA-256.

```bash
# macOS / Linux with Homebrew
brew install helm

# Windows
winget install Helm.Helm

# Any Linux: the official binary, verified against its published checksum
HELM_VERSION=v4.3.1
curl -fsSLO "https://get.helm.sh/helm-${HELM_VERSION}-linux-amd64.tar.gz"
curl -fsSL "https://get.helm.sh/helm-${HELM_VERSION}-linux-amd64.tar.gz.sha256sum" | sha256sum -c -
tar -xzf "helm-${HELM_VERSION}-linux-amd64.tar.gz" linux-amd64/helm
sudo install -m 0755 linux-amd64/helm /usr/local/bin/helm

helm version
# version.BuildInfo{Version:"v4.3.1", ... KubeClientVersion:"v1.37"}
```

The `.sha256sum` file contains the hash followed by the file name, so `sha256sum -c` checks the archive in the current directory directly. The Dockerfile in this repo uses the same download-and-verify pattern.

For a cluster, kind (Kubernetes in Docker) is the quickest local option:

```bash
kind create cluster --name learn-helm
kubectl cluster-info --context kind-learn-helm

helm env                  # where Helm keeps config, cache and plugins
helm completion bash > /etc/bash_completion.d/helm    # or zsh, fish, powershell
```

| `helm env` variable | Default on Linux | Holds |
| --- | --- | --- |
| `HELM_CONFIG_HOME` | `~/.config/helm` | `repositories.yaml`, registry credentials |
| `HELM_CACHE_HOME` | `~/.cache/helm` | Downloaded repo indexes and chart archives |
| `HELM_DATA_HOME` | `~/.local/share/helm` | Installed plugins |
| `HELM_NAMESPACE` | from kubeconfig | Default namespace for every command |
| `HELM_DRIVER` | `secret` | Release storage driver |

The example scripts point `HELM_CONFIG_HOME` and `HELM_CACHE_HOME` at a temp directory so they never touch your real repository list; see [`examples/lib/helm.sh`](examples/lib/helm.sh).

### 1.4 Core Vocabulary: Chart, Release, Revision, Repository

```mermaid
erDiagram
    REPOSITORY ||--o{ CHART_VERSION : publishes
    CHART_VERSION ||--o{ RELEASE : "installed as"
    RELEASE ||--|{ REVISION : "has history of"
    REVISION ||--|{ K8S_OBJECT : "rendered into"
    REVISION }o--|| CHART_VERSION : "built from"
```

| Term | Meaning | Example |
| --- | --- | --- |
| Chart | A directory (or `.tgz`) with `Chart.yaml`, `values.yaml` and `templates/` | `charts/hello-web` |
| Chart version | SemVer of the chart itself, in `Chart.yaml` `version:` | `0.1.0` |
| App version | Version of the software the chart deploys, informational | `appVersion: "1.29"` |
| Values | The configuration tree the templates read | `replicaCount: 2` |
| Release | One installed instance of a chart, unique per namespace | `demo` in namespace `web` |
| Revision | A numbered snapshot of a release; every install, upgrade and rollback adds one | `demo` revision 3 |
| Repository | An HTTP server with `index.yaml` plus archives | `https://stefanprodan.github.io/podinfo` |
| OCI registry | A container registry storing charts as OCI artifacts | `oci://ghcr.io/stefanprodan/charts/podinfo` |

The same chart can be installed many times: `helm install shop-eu` and `helm install shop-us` from one chart are two independent releases. Release names must be unique within a namespace and must be valid DNS labels (lower case, digits and `-`, at most 53 characters, because Helm appends suffixes).

### 1.5 Finding and Installing Charts: Repositories and OCI Registries

Charts come from two kinds of sources. Classic repositories are static web servers with an `index.yaml`. OCI registries (GHCR, ECR, ACR, Artifact Registry, Harbor, Docker Hub) store charts next to images and need no index.

```bash
# Classic HTTP repository: add once, refresh the index, then search it.
helm repo add podinfo https://stefanprodan.github.io/podinfo
helm repo update
helm search repo podinfo --versions | head -5
helm show values podinfo/podinfo | head -20       # read the defaults before installing

# Artifact Hub search across public repositories.
helm search hub podinfo

# OCI registry: no repo add, reference the chart directly. Always pin --version.
helm show chart oci://ghcr.io/stefanprodan/charts/podinfo --version 6.17.0
helm install podinfo oci://ghcr.io/stefanprodan/charts/podinfo --version 6.17.0 -n demo --create-namespace

# Download without installing, to read or vendor it.
helm pull oci://ghcr.io/stefanprodan/charts/podinfo --version 6.17.0 --untar -d /tmp/charts
```

6.17.0 is current at the time of writing; check with `helm search repo podinfo --versions`.

| | Classic repository | OCI registry |
| --- | --- | --- |
| Reference | `repo-name/chart` after `helm repo add` | `oci://host/path/chart` |
| Index | `index.yaml`, grows with every version | None; tags are the versions |
| Auth | Basic auth, client certs | `helm registry login host`, same credentials as images |
| Search | `helm search repo` | Registry UI or API; `helm search` does not search OCI |
| Immutability | Up to the server | Pin a digest: `oci://...@sha256:...` |
| Recommended for new charts | No | Yes (Stage 5) |

Never install without `--version` in automation. Without it Helm picks the newest version at that moment, so the same pipeline can deploy different code on different days.

### 1.6 The Starter Chart, File by File

The starter chart is a hardened nginx web server that serves a page built from a value. It is small enough to read in one sitting and covers every Stage 1-3 idea: helpers, conditionals, loops, a schema, a test hook, unit tests and packaging.

The examples in this guide use Helm's own formats: the chart is YAML plus Go templates, the unit tests are helm-unittest YAML suites, and the checks in `examples/` are Bash scripts that call `helm` and assert on its output. That is the toolchain Helm work happens in; there is no application code to write, so no TypeScript or Python appears. Go shows up only in the SDK masterclass, because Helm is a Go library.

```text
charts/hello-web/
├── Chart.yaml                  chart metadata: name, version, appVersion, kubeVersion
├── values.yaml                 documented defaults
├── values.schema.json          JSON Schema that every values tree must satisfy
├── .helmignore                 files left out of the packaged archive
├── templates/
│   ├── _helpers.tpl            named templates: names, labels, image reference
│   ├── configmap.yaml          the HTML page, built from .Values.message
│   ├── deployment.yaml         nginx-unprivileged, read-only root fs, probes
│   ├── service.yaml            ClusterIP Service on port 80 -> named port http
│   ├── serviceaccount.yaml     rendered only when serviceAccount.create is true
│   ├── hpa.yaml                rendered only when autoscaling.enabled is true
│   ├── httproute.yaml          Gateway API route, rendered only when enabled
│   ├── NOTES.txt               printed after install and upgrade
│   └── tests/
│       └── test-connection.yaml   a Pod that `helm test` runs
└── tests/                      helm-unittest suites (not packaged)
    ├── deployment_test.yaml
    ├── resources_test.yaml
    └── schema_test.yaml
```

| File | Rendered into a Kubernetes object? | Packaged? | Purpose |
| --- | --- | --- | --- |
| `Chart.yaml` | No | Yes | Identity and constraints of the chart |
| `values.yaml` | No | Yes | Defaults; the chart's public API |
| `values.schema.json` | No | Yes | Rejects bad values before anything renders |
| `templates/*.yaml` | Yes | Yes | One or more manifests per file |
| `templates/_*.tpl` | No (files starting with `_` are skipped) | Yes | Shared named templates |
| `templates/NOTES.txt` | No, printed to the terminal | Yes | Post-install instructions |
| `templates/tests/*` | Only during `helm test` | Yes | Smoke tests run in the cluster |
| `tests/*_test.yaml` | No | No (`/tests/` in `.helmignore`) | Unit tests run locally |

`helm create mychart` generates a similar scaffold. It is a good reference for conventions, but delete what you do not need: a chart that ships an Ingress, an HPA and a ServiceAccount nobody uses is more surface to maintain and test.

### 1.7 Line by Line: Chart.yaml and values.yaml

```yaml
apiVersion: v2
name: hello-web
description: A small, hardened web server chart that the learn-helm guide builds step by step.
type: application
version: 0.1.0
appVersion: "1.29"
kubeVersion: ">=1.29.0-0"
keywords:
  - nginx
  - learning
  - example
home: https://github.com/TheLearningHubOrg/learn-helm
sources:
  - https://github.com/TheLearningHubOrg/learn-helm
maintainers:
  - name: Manthan Ankolekar
    url: https://github.com/TheLearningHubOrg
annotations:
  category: Example
```

| Line / field | Role | What happens at runtime |
| :--- | :--- | :--- |
| `apiVersion: v2` | Chart API version | Helm 3 and 4 both read v2. `v1` charts (Helm 2) still load but use `requirements.yaml`. |
| `name: hello-web` | Chart name | Must match the directory name when packaged. Becomes `.Chart.Name` and part of resource names. |
| `type: application` | Installable chart | `library` charts only provide named templates and cannot be installed (3.5). |
| `version: 0.1.0` | Chart SemVer | Archive name `hello-web-0.1.0.tgz`; `--version` constraints match against it. Bump it on every change. |
| `appVersion: "1.29"` | Version of nginx | Quoted so YAML keeps it a string (`1.30` unquoted would become `1.3`). The image helper uses it as the default tag. |
| `kubeVersion` | Supported clusters | Install fails with `chart requires kubeVersion: >=1.29.0-0 which is incompatible with Kubernetes v1.28.x`. The `-0` suffix lets pre-release cluster versions such as `v1.30.1-eks-abc` match. |
| `home`, `sources`, `maintainers` | Metadata | Shown by `helm show chart` and Artifact Hub. |
| `annotations` | Free-form metadata | Read by tools (Artifact Hub, internal catalogues), ignored by Helm. |

The first lines of `values.yaml` define the chart's public interface:

```yaml
replicaCount: 2

image:
  repository: nginxinc/nginx-unprivileged
  tag: ""
  pullPolicy: IfNotPresent

message: "Hello from Helm"

env: {}

serviceAccount:
  create: true
  name: ""
  automount: false
```

| Key | Why it looks like this |
| --- | --- |
| `replicaCount: 2` | Two replicas so a node drain never takes the site down. Ignored when the HPA is on. |
| `image.tag: ""` | Empty means "use `appVersion`", so bumping `appVersion` moves the image too. Users can still pin a tag. |
| `message` | The one piece of content. It is HTML-escaped in the template so `<script>` in a value cannot inject markup. |
| `env: {}` | An empty map, not `null`, so templates can `range` over it and the schema can type its entries. |
| `serviceAccount.automount: false` | nginx never calls the Kubernetes API, so no token is mounted into the pod. |

Treat `values.yaml` as an API. Renaming a key is a breaking change for every user's override file, so it needs a major chart version bump or a compatibility shim.

### 1.8 First Install, Upgrade, Rollback and Uninstall

```bash
# Render locally first: no cluster needed, nothing applied.
helm template demo charts/hello-web --namespace web | less

# Install into a new namespace and wait until the pods are Ready.
helm install demo charts/hello-web --namespace web --create-namespace --wait --timeout 3m

# The idempotent form CI should use: install if missing, upgrade if present.
helm upgrade --install demo charts/hello-web -n web --set message="Second revision" --wait

# Run the chart's smoke test (templates/tests/test-connection.yaml).
helm test demo -n web --logs

# History, then roll back to revision 1. A rollback creates revision 3; it does not delete revision 2.
helm history demo -n web
helm rollback demo 1 -n web --wait

# Remove every object the release owns. --keep-history keeps the records for auditing.
helm uninstall demo -n web
```

Example output of `helm history demo -n web` after the rollback:

```text
REVISION  UPDATED                   STATUS      CHART            APP VERSION  DESCRIPTION
1         Tue Nov  3 10:01:12 2026  superseded  hello-web-0.1.0  1.29         Install complete
2         Tue Nov  3 10:03:40 2026  superseded  hello-web-0.1.0  1.29         Upgrade complete
3         Tue Nov  3 10:05:02 2026  deployed    hello-web-0.1.0  1.29         Rollback to 1
```

Every release revision moves through a small state machine. Knowing it explains most "another operation is in progress" errors.

```mermaid
stateDiagram-v2
    [*] --> pending_install: helm install
    pending_install --> deployed: success
    pending_install --> failed: error or timeout
    deployed --> superseded: a newer revision is deployed
    deployed --> pending_upgrade: helm upgrade
    pending_upgrade --> deployed: success, new revision
    pending_upgrade --> failed: error or timeout
    deployed --> pending_rollback: helm rollback
    pending_rollback --> deployed: success, new revision
    failed --> pending_upgrade: helm upgrade again
    deployed --> uninstalling: helm uninstall
    uninstalling --> uninstalled: with --keep-history
    uninstalling --> [*]: records deleted
```

If the Helm process is killed (CI job cancelled, laptop closed) while a revision is `pending-install`, `pending-upgrade` or `pending-rollback`, the next command fails with `Error: UPGRADE FAILED: another operation (install/upgrade/rollback) is in progress`. Stage 4 shows how to recover; the short version is `helm rollback demo <last good revision>`.

Helm keeps 10 revisions per release by default (`--history-max`, 0 means unlimited). Old revisions are deleted after each upgrade, so the Secret count stays bounded.

### 1.9 Inspecting Releases: list, status, get and history

```bash
helm list -n web                     # deployed releases in a namespace
helm list -A --all                   # every namespace, every status (failed, pending...)
helm status demo -n web              # status, last deployed time, NOTES
helm get values demo -n web          # only the values the user supplied
helm get values demo -n web --all    # supplied values merged with chart defaults
helm get manifest demo -n web        # exactly what was applied, after rendering
helm get manifest demo -n web --revision 1
helm get hooks demo -n web           # hook manifests, which get manifest omits
helm get notes demo -n web
helm get metadata demo -n web        # chart, version, namespace, revision, status
helm history demo -n web -o json | jq '.[] | {revision, status, description}'
```

| Question | Command | Gotcha |
| --- | --- | --- |
| What did the user override? | `helm get values NAME` | Shows only user values. Add `--all` to see the effective tree. |
| What is running according to Helm? | `helm get manifest NAME` | What Helm applied, not the live state. Something may have changed the object since; compare with `kubectl diff`. |
| What changed between revisions? | `diff <(helm get manifest NAME --revision 2) <(helm get manifest NAME --revision 3)` | The helm-diff plugin does this against the live cluster too. |
| Why did it fail? | `helm status NAME` plus `helm history NAME` | The description column holds the error text. |
| Which releases are stuck? | `helm list -A --pending` or `--failed` | Failed releases are hidden from plain `helm list`. |

### 1.10 Pitfalls

| Pitfall | Symptom | Fix |
| --- | --- | --- |
| Installing without `--version` | Two pipeline runs deploy different chart versions | Pin `--version` (and in Stage 5, a digest). |
| Forgetting `-n` | `Error: release: not found`, or a second copy of the app in `default` | Set `HELM_NAMESPACE` or always pass `-n`. Releases are per namespace. |
| `helm install` in CI | `Error: INSTALLATION FAILED: cannot re-use a name that is still in use` on the second run | Use `helm upgrade --install`. |
| Killing Helm mid-upgrade | `another operation (install/upgrade/rollback) is in progress` | `helm history` to find the last `deployed` revision, then `helm rollback NAME REV`. |
| Editing objects with `kubectl edit` | Next upgrade reverts your change, or with server-side apply fails with a field conflict | Change values and upgrade. Treat Helm-owned objects as read-only. |
| Unquoted `appVersion: 1.10` | Chart reports app version `1.1` | Quote it: `appVersion: "1.10"`. |
| Expecting rollback to restore data | PersistentVolume contents are unchanged after `helm rollback` | Rollback re-applies manifests only. Back up data separately. |
| Reading values from `helm get values` without `--all` | Script sees empty output and assumes defaults are missing | Use `--all` for the merged tree. |
| A release name longer than 53 characters, or with upper case | `invalid release name, must match regex ... and the length must not be longer than 53` | Shorter release names; let `fullnameOverride` handle object names. |

### 1.11 Best Practices

- **Render before you apply**: `helm template` and `helm upgrade --dry-run=server` show the exact objects before they reach the cluster.
- **Use `helm upgrade --install` in automation**: one command that is safe to re-run.
- **Pin chart versions everywhere**: reproducible deploys, and a clear audit trail of what changed.
- **Pass `--wait=watcher` with a `--timeout`**: a release is not "deployed" until its pods are Ready, and a timeout turns a hang into a failure your pipeline can see.
- **One release per app per namespace**: shared releases couple unrelated teams' upgrades and rollbacks.
- **Keep values in files under version control, not in `--set` flags**: files are reviewable and diffable; flags vanish with the shell history.
- **Restrict who can read Secrets in release namespaces**: release records contain every value, including passwords passed as values.

### 1.12 Hands-on Exercise

1. Create a kind cluster and install the starter chart as release `demo` in namespace `web` with `--wait`.
2. Upgrade it with `--set message="Revision two" --set replicaCount=3`, then check `helm get values demo -n web` and `kubectl get deploy -n web`.
3. Roll back to revision 1 and confirm the page text with `kubectl port-forward svc/demo-hello-web 8080:80 -n web` and `curl -s localhost:8080 | grep h1`.

Expected result: `helm history demo -n web` shows three revisions (`superseded`, `superseded`, `deployed`), the Deployment has 2 replicas again, and the page shows `<h1>Hello from Helm</h1>`.

The CI `cluster` job in [`.github/workflows/ci.yml`](.github/workflows/ci.yml) performs the same install, test, upgrade and rollback sequence, and [`examples/01-first-render/render.sh`](examples/01-first-render/render.sh) checks the offline part (names, install order, `--set`).

[Back to top ⤴️](#-table-of-contents)

---

## 2. Stage 2: Templates & Values

Templates are where charts succeed or fail. This stage covers how Helm turns templates and values into manifests, the objects and functions templates can use, and the control structures and scoping rules that trip up almost everyone. Prerequisite: Stage 1. Afterwards you can write templates for any Kubernetes object, make them configurable without making them fragile, and debug a broken render in minutes.

```mermaid
flowchart TD
    L["Load chart and subcharts"] --> M["Merge values: defaults, parent, -f files, --set flags"]
    M --> V["Validate merged values against values.schema.json"]
    V --> T["Execute templates: Go text/template + Sprig + Helm functions"]
    T --> Y["Split output on --- and parse each document as YAML"]
    Y --> S["Sort objects by kind (install order)"]
    S --> O["helm template prints / helm install applies"]
```

### 2.1 The Rendering Pipeline

Helm's template engine is Go's `text/template` package plus the Sprig function library plus a handful of Helm-specific functions (`include`, `tpl`, `required`, `lookup`, `toYaml` and friends). Three facts about it shape everything else:

1. **It is a text engine, not a YAML engine.** Templates produce a string. Helm only parses the result as YAML after rendering, so indentation and quoting are your job. A template can produce perfectly valid text that is invalid YAML, or valid YAML that means something you did not intend.
2. **Every file in `templates/` is rendered with the same top-level context**, the object that holds `.Values`, `.Release`, `.Chart` and the rest. Named templates from every file (and every subchart) share one global namespace.
3. **Errors surface at two points.** Template errors (`nil pointer evaluating`, `required` failures) stop rendering with a file and line number. YAML errors appear after rendering, as `YAML parse error on hello-web/templates/deployment.yaml: error converting YAML to JSON: yaml: line 12: did not find expected key`. The line number points into the *rendered* output of that file, not the template source, which is why `--debug` (print the output anyway) matters.

```bash
helm template demo charts/hello-web                          # render everything
helm template demo charts/hello-web -s templates/service.yaml # one file (-s is --show-only)
helm template demo charts/hello-web --debug                  # print the rendered output even when YAML parsing fails
helm template demo charts/hello-web --kube-version 1.31.0 --api-versions gateway.networking.k8s.io/v1
```

`helm template` runs without a cluster, so `.Capabilities` holds defaults (the client's Kubernetes version and the built-in API list) and `lookup` returns empty maps. `helm install --dry-run=server` renders against the real cluster and validates the objects, without persisting anything.

### 2.2 Built-in Objects

| Object | Common fields | Example use |
| --- | --- | --- |
| `.Values` | Your merged values tree | `{{ .Values.replicaCount }}` |
| `.Release` | `.Name`, `.Namespace`, `.Revision`, `.IsInstall`, `.IsUpgrade`, `.Service` (always `Helm`) | Resource names, `app.kubernetes.io/instance` label |
| `.Chart` | Every `Chart.yaml` field, capitalised: `.Name`, `.Version`, `.AppVersion`, `.Annotations` | `helm.sh/chart` label, default image tag |
| `.Capabilities` | `.KubeVersion.Version`, `.KubeVersion.Major`/`.Minor`, `.APIVersions.Has "group/version/Kind"`, `.HelmVersion` | Render an object only if the cluster serves its API |
| `.Files` | `.Get`, `.GetBytes`, `.Glob`, `.Lines`, `.AsConfig`, `.AsSecrets` | Ship config files inside the chart (2.8) |
| `.Template` | `.Name` (current file path), `.BasePath` (`<chart>/templates`) | `include (print $.Template.BasePath "/configmap.yaml") .` |

The starter uses `.Template.BasePath` for a checksum annotation, one of the most useful Helm idioms:

```yaml
template:
  metadata:
    annotations:
      checksum/config: {{ include (print $.Template.BasePath "/configmap.yaml") . | sha256sum }}
```

| Piece | Role | What happens at runtime |
| :--- | :--- | :--- |
| `print $.Template.BasePath "/configmap.yaml"` | Builds the path `hello-web/templates/configmap.yaml` | Template names are paths relative to the chart root, including the chart name |
| `include ... .` | Renders that file with the current context | Returns the ConfigMap's YAML as a string |
| `\| sha256sum` | Hashes the string | A 64-character hex digest |
| Annotation on the pod template | Part of the Deployment's pod spec | A new page changes the hash, the pod template changes, and Kubernetes rolls the pods. Without it, a ConfigMap change would not restart anything. |

`.Release.Revision` changes on every upgrade. Never put it in a pod template or a ConfigMap that feeds a checksum, or every `helm upgrade` restarts every pod even when nothing changed. The starter deliberately prints the chart version, not the revision, in its page.

`.Capabilities.APIVersions.Has` is how a chart adapts to the cluster it lands on:

```yaml
{{- if and .Values.httpRoute.enabled (.Capabilities.APIVersions.Has "gateway.networking.k8s.io/v1/HTTPRoute") }}
apiVersion: gateway.networking.k8s.io/v1
kind: HTTPRoute
# ...
{{- end }}
```

Use this sparingly. Silently skipping a resource the user asked for hides configuration errors; the starter chart prefers to fail loudly (2.4) and lets `helm template --api-versions` supply the API in offline renders.

### 2.3 Values: Files, Flags and Precedence

Values are merged from several sources. Later sources win, and maps merge key by key rather than replacing each other.

```mermaid
flowchart LR
    A["chart values.yaml"] --> B["parent chart values for this subchart"]
    B --> C["-f file1.yaml"]
    C --> D["-f file2.yaml (later file wins)"]
    D --> E["--set / --set-string / --set-json / --set-file / --set-literal"]
    E --> F["merged .Values"]
```

The script [`examples/02-values-precedence/precedence.sh`](examples/02-values-precedence/precedence.sh) proves each rule against the starter chart, using [`staging.yaml`](examples/02-values-precedence/staging.yaml) and [`canary.yaml`](examples/02-values-precedence/canary.yaml):

```bash
helm template demo charts/hello-web -f staging.yaml -f canary.yaml --set replicaCount=5
```

| Source | Sets | Result |
| --- | --- | --- |
| `values.yaml` | `replicaCount: 2`, `message`, `resources.requests.cpu: 50m`, `resources.requests.memory: 32Mi` | defaults |
| `staging.yaml` | `replicaCount: 3`, `message: Staging`, `resources.requests.cpu: 100m` | cpu overridden, memory kept (deep merge) |
| `canary.yaml` | `message: Canary`, `podLabels.track: canary` | message overridden again, replicaCount 3 survives |
| `--set replicaCount=5` | `replicaCount` | 5: flags beat every file |

#### The `--set` family

| Flag | Parses the value as | Example | Use it for |
| --- | --- | --- | --- |
| `--set` | Integers, `true`/`false`, `null`, otherwise string | `--set replicaCount=3` | Numbers and booleans |
| `--set-string` | Always a string | `--set-string image.tag=2` | Tags, versions, anything that looks numeric |
| `--set-json` | JSON | `--set-json 'tolerations=[{"key":"dedicated","operator":"Exists"}]'` | Lists and objects in one flag |
| `--set-file` | The contents of a file, as a string | `--set-file config=./nginx.conf` | Multi-line text |
| `--set-literal` | One raw string, no splitting on `,` or `=` | `--set-literal 'message=a,b=c'` | Values containing commas |

Path syntax for `--set`: `a.b.c=v` for nesting, `list[0].name=x` for list items, `a\.b=v` for a key with a literal dot (for example annotation keys: `--set podAnnotations.prometheus\.io/scrape=true`), and `key=null` to delete a default key.

Type surprises are the most common values bug. The starter's schema declares `image.tag` a string, so a numeric tag fails early with a precise message instead of rendering `image: nginx:2` from an integer or, worse, `1.3` from an unquoted YAML `1.30`:

```text
$ helm template demo charts/hello-web --set image.tag=2
Error: values don't meet the specifications of the schema(s) in the following chart(s):
hello-web:
- at '/image/tag': got number, want string
```

```bash
helm template demo charts/hello-web --set-string image.tag=2   # image: "nginxinc/nginx-unprivileged:2"
helm template demo charts/hello-web --set resources.limits=null # limits block removed
```

Lists do not merge. If `values.yaml` has `tolerations: [a, b]` and your file sets `tolerations: [c]`, the result is `[c]`. Design values as maps when users need to add one entry without restating the others (the starter's `env` is a map for exactly this reason).

`--reuse-values` on upgrade takes the previous release's user values and merges your new flags on top. It also ignores any new defaults the chart's new version added to `values.yaml`, which causes `nil pointer` errors when a new template reads a key the old values do not have. Prefer passing the full set of values files on every upgrade; if you must reuse, `--reset-then-reuse-values` applies the new chart defaults first.

### 2.4 Functions and Pipelines

A pipeline passes the result of one function as the **last** argument of the next: `{{ .Values.name | upper | quote }}` is `quote (upper .Values.name)`. That is why `default` reads backwards: `{{ .Values.tag | default "latest" }}` is `default "latest" .Values.tag`.

[`examples/03-template-functions/functions.sh`](examples/03-template-functions/functions.sh) builds a scratch chart and asserts the output of each of these:

```yaml
data:
  quoted: {{ .Values.port | quote }}                     # "8080"
  defaulted: {{ .Values.missing | default "fallback" | quote }}
  zeroDefault: {{ .Values.zero | default 5 | quote }}     # "5", not "0"
  upper: {{ .Values.name | upper | quote }}               # "WEB"
  joined: {{ .Values.tags | join "," | quote }}           # "blue,green"
  env: {{ ternary "prod" "dev" .Values.production | quote }}
  greeting: {{ tpl .Values.greeting . | quote }}          # value contains {{ .Release.Name }}
  nested: |
    {{- toYaml .Values.nested | nindent 4 }}
```

| Function | What it does | Gotcha |
| --- | --- | --- |
| `quote`, `squote` | Wrap in double or single quotes | Use for every string that YAML might misread (`yes`, `on`, `1.10`, `0777`). |
| `default D V` | `V` unless it is empty, else `D` | "Empty" includes `0`, `false`, `""`, empty list and map. `replicas: 0` with `default 1` gives 1. Use `hasKey` or `ternary` when zero is meaningful. |
| `required "msg" V` | Fails the render with `msg` if `V` is nil or `""` | An empty list or map passes. Use `fail` with your own check for those. |
| `fail "msg"` | Always fails the render | Starter uses it for `minReplicas > maxReplicas` and for an HTTPRoute with no Gateway. |
| `toYaml`, `toJson`, `toToml` | Serialise a value | `toYaml` sorts map keys and ends without a trailing newline. |
| `fromYaml`, `fromJson` | Parse a string into a map | Errors are returned inside the map under `Error`, not raised. |
| `indent N`, `nindent N` | Indent every line; `nindent` adds a leading newline first | Pair `{{-` with `nindent` so the block starts on its own line at the right depth. |
| `include "name" ctx` | Render a named template to a string | Can be piped (`include ... \| nindent 4`), unlike `template`. |
| `tpl STRING ctx` | Render a string as a template | Lets users put `{{ .Release.Name }}` inside values. Never `tpl` untrusted input. |
| `printf`, `trunc`, `trimSuffix`, `replace`, `lower`, `upper` | String handling | `trunc 63` for any value used as a name or label. |
| `b64enc`, `sha256sum`, `randAlphaNum` | Encoding and hashing | `randAlphaNum` changes on every render: see Stage 4 for stable generated secrets. |
| `hasKey`, `dig`, `get`, `pluck`, `merge`, `mergeOverwrite`, `deepCopy` | Map access and merging | `merge` mutates its first argument; pass `(deepCopy ...)` if you need the original later. |
| `lookup "v1" "Secret" ns name` | Read a live object during install or upgrade | Returns an empty map in `helm template` and `--dry-run=client`. |
| `semverCompare ">=1.31-0" .Capabilities.KubeVersion.Version` | Version checks | Add `-0` to constraints so managed-cluster versions like `v1.32.3-gke.100` match. |
| `html`, `urlquery`, `js` | Go built-in escapers | The starter escapes `message` with `html` before placing it in the page. |

`required` gives users a clear message instead of a broken manifest:

```yaml
stringData:
  password: {{ required "dbPassword is required when strict is true" .Values.dbPassword | quote }}
```

```text
Error: execution error at (fn/templates/required.yaml:7:15): dbPassword is required when strict is true
```

### 2.5 Flow Control: if, with and range

Go templates have three block actions. Each tests a value for "truthiness", where `false`, `0`, `nil`, `""`, and empty lists and maps are false and everything else is true.

```yaml
{{- if .Values.autoscaling.enabled }}            # if / else if / else
...
{{- end }}

{{- with .Values.nodeSelector }}                  # if non-empty, AND rebinds the dot to the value
nodeSelector:
  {{- toYaml . | nindent 8 }}
{{- end }}

{{- range $name, $value := .Values.env }}         # loop over a map (sorted keys) or a list
- name: {{ $name }}
  value: {{ $value | quote }}
{{- end }}
```

| Construct | Dot inside the block | Typical use in the starter |
| --- | --- | --- |
| `if COND` | Unchanged | `{{- if not .Values.autoscaling.enabled }} replicas: ...` |
| `with VALUE` | `VALUE` | Optional blocks: `nodeSelector`, `tolerations`, `affinity`, `podAnnotations` |
| `with VALUE ... else` | `VALUE` in the main branch, unchanged in `else` | A default block when the user gave none |
| `range LIST` / `range $i, $v := LIST` | Current element | Lists of ports, hosts, volumes |
| `range $k, $v := MAP` | Current value | Env vars, labels. Keys are visited in **sorted** order, so output is deterministic. |

Because `range` over a map sorts keys, the starter renders `env: {ZETA: last, ALPHA: 1}` as `ALPHA` then `ZETA`. That stability matters: if the order changed between renders, every upgrade would rewrite the Deployment and restart the pods.

#### Whitespace control

`{{-` trims all whitespace (including newlines) *before* the action; `-}}` trims whitespace *after* it. Actions on their own line without dashes leave a blank line behind. [`examples/04-flow-and-scope/flow.sh`](examples/04-flow-and-scope/flow.sh) counts them:

```yaml
data:                    # loose.yaml renders 2 blank lines inside data
  {{ if true }}
  enabled: "yes"
  {{ end }}
```

```yaml
data:                    # tight.yaml renders clean YAML
  {{- if true }}
  enabled: "yes"
  {{- end }}
```

The usual pattern is `{{-` on control lines and no right-hand dash, plus `nindent` for blocks. A right-hand `-}}` placed carelessly glues the next line onto the current one (`labels:app: web`), which then fails YAML parsing.

### 2.6 Variables and Scope

The dot (`.`) is the *current context*. At the top of a template it is the root object; inside `with` and `range` it becomes the value being processed. `$` always refers to the root, so `$.Release.Name` works anywhere.

```mermaid
flowchart TD
    R["Root context: . = { Values, Release, Chart, ... }"] --> W["with .Values.labels: . = the labels map"]
    R --> G["range $name, $port := .Values.ports: . = current port"]
    W --> X1[".Release.Name fails here"]
    W --> X2["$.Release.Name works here"]
    G --> X3["$.Release.Name works here"]
```

```yaml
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
```

Forgetting the `$` is the classic scope bug. Helm 4 reports it like this:

```text
Error: flow/templates/broken.yaml:5:19
  executing "flow/templates/broken.yaml" at <.Release.Name>:
    nil pointer evaluating interface {}.Name
```

Read it as "at `.Release.Name`, the dot did not have a `Release` field". Look for the nearest enclosing `with` or `range`.

Variables are declared with `:=` and reassigned with `=`. They are scoped to the block they are declared in, so a value set inside `range` is not visible after `end` unless the variable was declared outside first:

```yaml
{{- $hasTLS := false }}
{{- range .Values.httpRoute.hostnames }}
{{- if hasPrefix "secure." . }}{{- $hasTLS = true }}{{- end }}
{{- end }}
tls: {{ $hasTLS }}
```

### 2.7 Named Templates and _helpers.tpl

`define` declares a named template, `include` renders it into a string. Files starting with `_` are loaded but never emitted as manifests, so `_helpers.tpl` is the conventional home for them.

```yaml
{{- define "hello-web.selectorLabels" -}}
app.kubernetes.io/name: {{ include "hello-web.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}

{{- define "hello-web.labels" -}}
helm.sh/chart: {{ include "hello-web.chart" . }}
{{ include "hello-web.selectorLabels" . }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end }}
```

```yaml
metadata:
  labels:
    {{- include "hello-web.labels" . | nindent 4 }}
```

| Line / API | Role | What happens at runtime |
| :--- | :--- | :--- |
| `define "hello-web.labels" -}}` | Declares a template in the chart-wide namespace | The `-}}` drops the newline after the header, so output starts with `helm.sh/chart` |
| `include "hello-web.selectorLabels" .` | Nested include, passing the same context | Selector labels are a strict subset of common labels |
| `{{- end }}` | Ends the definition | The `{{-` removes the trailing newline |
| `include ... . \| nindent 4` | Call site | Newline plus four spaces before each line, so the block sits under `labels:` |

Rules that keep helpers safe:

- **Prefix every name with the chart name** (`hello-web.labels`, not `labels`). Templates from all subcharts share one namespace, and the last definition loaded wins silently.
- **Use `include`, not `template`.** `template` writes directly to the output and cannot be piped, so you cannot indent it.
- **Pass the context explicitly.** Inside `range`, pass `$` (`include "hello-web.labels" $`). For extra parameters, pass a dict: `include "hello-web.env" (dict "root" $ "vars" .Values.env)`.
- **Keep selector labels stable.** `spec.selector` is immutable on Deployments and StatefulSets. Adding `version` to selector labels makes the next upgrade fail with `field is immutable`.

The starter's `fullname` helper also shows a naming rule worth copying: if the release name already contains the chart name, it is not repeated, so `helm install hello-web` gives objects named `hello-web` instead of `hello-web-hello-web`. The unit test `does not repeat the chart name when the release already contains it` pins that behaviour.

### 2.8 Working with Files Inside a Chart

Files outside `templates/` that are not excluded by `.helmignore` are available through `.Files`. They are not rendered as templates unless you pass them through `tpl`.

```text
charts/proxy/
├── files/
│   ├── nginx.conf
│   └── mime/extra.types
└── templates/configmap.yaml
```

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: {{ include "proxy.fullname" . }}
data:
  # one file, verbatim
  nginx.conf: |-
    {{- .Files.Get "files/nginx.conf" | nindent 4 }}
  # every file matching a glob, keyed by base name
  {{- (.Files.Glob "files/mime/*").AsConfig | nindent 2 }}
```

| Method | Returns | Use for |
| --- | --- | --- |
| `.Files.Get "path"` | File contents as a string (empty if missing) | Single config files |
| `.Files.GetBytes "path"` | `[]byte` | Binary content you then `b64enc` |
| `.Files.Glob "pattern"` | A file set | Many files at once |
| `(.Files.Glob ...).AsConfig` | YAML map of name to contents | ConfigMap `data` |
| `(.Files.Glob ...).AsSecrets` | YAML map of name to base64 contents | Secret `data` |
| `.Files.Lines "path"` | List of lines | Looping over line-based files |

Charts cannot read files from `templates/` through `.Files`, and `.Files.Get` returns an empty string for a missing path instead of failing. Wrap important files: `{{ required "files/nginx.conf is missing" (.Files.Get "files/nginx.conf") }}`. Remember the 1 MiB release-record limit from 1.2: large files belong in an image or a volume, not in a chart.

### 2.9 NOTES.txt and Debugging Renders

`templates/NOTES.txt` is rendered like any template and printed after `helm install` and `helm upgrade`. Use it for the two or three commands a user needs next. The starter prints a port-forward command, or the Gateway name when the HTTPRoute is enabled:

```text
{{ .Chart.Name }} {{ .Chart.AppVersion }} is running as release "{{ .Release.Name }}" in namespace "{{ .Release.Namespace }}".
{{- if .Values.httpRoute.enabled }}

Traffic reaches the Service through Gateway "{{ (first .Values.httpRoute.parentRefs).name }}".
{{- else }}

Forward a local port to the Service:
  kubectl --namespace {{ .Release.Namespace }} port-forward svc/{{ include "hello-web.fullname" . }} 8080:{{ .Values.service.port }}
{{- end }}
```

A debugging loop that finds almost any template bug:

```mermaid
flowchart TD
    A["helm lint --strict chart"] -->|template or YAML error| B["helm template NAME chart --debug -s templates/FILE.yaml"]
    B -->|nil pointer at .X| C["Check scope: with/range changed the dot; use $"]
    B -->|yaml: line N| D["Read line N of the --debug output: indentation, missing nindent, stray -}}"]
    B -->|renders fine| E["helm install NAME chart --dry-run=server"]
    E -->|API rejects object| F["Field or apiVersion wrong for this cluster"]
    E -->|ok| G["helm upgrade --install, then helm get manifest NAME"]
```

| Tool | Needs a cluster | Catches |
| --- | --- | --- |
| `helm lint --strict` | No | Template errors, YAML errors, missing `Chart.yaml` fields, schema violations with default values |
| `helm template --debug` | No | Shows the broken output so you can read the offending line |
| `helm template -s FILE` | No | Narrows output to one file |
| `helm install --dry-run=server` | Yes | API validation, admission webhooks, `lookup` results, real `.Capabilities` |
| `kubeconform` on rendered output | No | Unknown fields and wrong types against Kubernetes and CRD schemas (3.8) |
| `{{ fail (toYaml .Values.x) }}` | No | Temporary "print debugging" of a value mid-render |

### 2.10 Pitfalls

| Pitfall | Symptom | Fix |
| --- | --- | --- |
| Missing `$` inside `with` or `range` | `nil pointer evaluating interface {}.Name` at `<.Release.Name>` | Use `$.Release.Name`, or pass `$` into `include`. |
| `toYaml` without `nindent` | `error converting YAML to JSON: yaml: line N: did not find expected key` | `{{- toYaml .Values.x \| nindent 8 }}` at the right depth. |
| `template` instead of `include` | Cannot pipe to `nindent`; block lands at column 0 | Always `include`. |
| `default` on a value that can be 0 or false | `replicas: 0` silently becomes 1; `enabled: false` becomes true | `{{ if hasKey .Values "replicas" }}` or `ternary`. |
| Unquoted strings | `version: 1.10` renders as `1.1`; `country: NO` becomes `false` in YAML 1.1 parsers | `\| quote`, and quote in values files. |
| `--set` with a numeric tag | Schema error `got number, want string`, or `image: nginx:2` with no schema | `--set-string`. |
| Expecting lists to merge | Overriding `tolerations` drops the chart's defaults | Design extensible inputs as maps; document list replacement. |
| `.Release.Revision` in a pod template | Every upgrade restarts all pods | Hash only content that matters (checksum annotation). |
| Helper names without a chart prefix | A subchart's `fullname` silently replaces yours | Prefix: `mychart.fullname`. |
| `--reuse-values` across chart versions | New template reads a key that old values lack: `nil pointer` | Pass full values files, or `--reset-then-reuse-values`. |
| `tpl` on user-controlled strings | Values can execute arbitrary template code, including `lookup` | Only `tpl` values written by the platform team. |

### 2.11 Best Practices

- **Quote every string you do not control**: YAML type guessing is the root of half of all template bugs.
- **Use `{{-` plus `nindent` for every block**: it is the one indentation pattern that reads the same everywhere.
- **Fail early with `required` and `fail`**: a clear error at render time beats a CrashLoopBackOff in production.
- **Keep logic in `_helpers.tpl`, keep manifests readable**: reviewers should see the object shape at a glance.
- **Model optional sections as `with` blocks over maps**: absent values produce no keys at all, not `nodeSelector: null`.
- **Keep output deterministic**: sorted maps, no random values, no timestamps; identical input must give identical manifests so upgrades are no-ops.
- **Render in CI with several values files**: defaults, every feature enabled, and a minimal production file.

### 2.12 Hands-on Exercise

Add an optional `extraVolumes` feature to the starter chart:

1. Add `extraVolumes: []` and `extraVolumeMounts: []` to `values.yaml` and the schema (`type: array`).
2. In `deployment.yaml`, append them to `volumes` and the container's `volumeMounts` with `{{- with }}` and `toYaml | nindent`.
3. Add a helm-unittest case that sets one `emptyDir` volume named `cache` mounted at `/var/cache/app` and asserts `spec.template.spec.volumes[2].name` equals `cache`.

Expected output: `helm template demo charts/hello-web --set-json 'extraVolumes=[{"name":"cache","emptyDir":{}}]' --set-json 'extraVolumeMounts=[{"name":"cache","mountPath":"/var/cache/app"}]' -s templates/deployment.yaml` shows three volumes, and `helm unittest charts/hello-web` reports 26 passing tests. The `env`, `nodeSelector` and `tolerations` blocks in [`templates/deployment.yaml`](charts/hello-web/templates/deployment.yaml) are the patterns to copy, and [`tests/deployment_test.yaml`](charts/hello-web/tests/deployment_test.yaml) shows how to assert on list items.

[Back to top ⤴️](#-table-of-contents)

---

## 3. Stage 3: Chart Development: Schemas, Dependencies, Testing & Packaging

Stage 2 made templates work; this stage makes a chart something other people can depend on. It covers `Chart.yaml` in depth, validating values with JSON Schema, composing charts from dependencies and library charts, three layers of testing, and packaging into a repository. Prerequisite: Stages 1 and 2. Afterwards you can ship a chart that rejects bad input, is covered by fast unit tests, and is published as a versioned, reproducible archive.

```mermaid
flowchart LR
    E["Edit templates and values"] --> L["helm lint --strict"]
    L --> U["helm unittest (YAML suites)"]
    U --> K["helm template | kubeconform"]
    K --> I["kind: helm install --wait + helm test"]
    I --> P["helm package + helm repo index or helm push"]
    P --> R["Consumers: helm install --version X"]
```

### 3.1 Chart.yaml in Depth

| Field | Required | Meaning | Rules worth knowing |
| --- | --- | --- | --- |
| `apiVersion` | Yes | Chart API: `v2` for Helm 3 and 4 | `v1` is Helm 2 format; a `v3` chart API is in development for Helm 4 and not yet the default. |
| `name` | Yes | Chart name | Lower case, digits and dashes. Must equal the directory name inside the archive. |
| `version` | Yes | Chart SemVer 2 version | Pre-releases (`1.2.0-rc.1`) are hidden from `helm search` and version ranges unless you pass `--devel`. |
| `appVersion` | No | Version of the packaged software | Free text; quote it. Not used for resolution. |
| `kubeVersion` | No | SemVer range of supported clusters | Add `-0` (`>=1.29.0-0`) or pre-release cluster versions such as `v1.31.2-eks-7f9249a` fail the check. |
| `type` | No | `application` (default) or `library` | Library charts cannot be installed. |
| `dependencies` | No | Subcharts | See 3.3. Replaces Helm 2's `requirements.yaml`. |
| `description`, `keywords`, `home`, `sources`, `icon`, `maintainers` | No | Metadata | `helm lint` reports `icon is recommended` as INFO. |
| `deprecated` | No | `true` marks the chart deprecated | `helm lint` and Artifact Hub show it. |
| `annotations` | No | Arbitrary string map | Artifact Hub reads `artifacthub.io/*` keys (changes, images, license). |

Version discipline: bump `version` on **every** change to the chart, including a values default or a comment in a template. Two different archives with the same version number poison caches, break `helm dependency build` digests and make rollbacks ambiguous. Bump `appVersion` when the default image changes.

| Change | Chart version bump |
| --- | --- |
| New optional value with a safe default | Minor |
| Template bug fix with no values change | Patch |
| Renamed or removed value, changed default that alters behaviour, changed selector labels | Major |
| New `appVersion` (image) only | Minor, or patch if the app change is a patch |

### 3.2 Validating Values with values.schema.json

If a chart contains `values.schema.json`, Helm validates the **merged** values against it on `install`, `upgrade`, `template` and `lint`, before any template runs. Helm 4 uses a validator that understands JSON Schema drafts 4 through 2020-12; the starter declares draft-07, which every Helm 3.x and 4.x release understands.

```json
{
  "$schema": "http://json-schema.org/draft-07/schema#",
  "type": "object",
  "required": ["replicaCount", "image", "message", "service", "containerPort"],
  "properties": {
    "replicaCount": { "type": "integer", "minimum": 1 },
    "image": {
      "type": "object",
      "required": ["repository"],
      "additionalProperties": false,
      "properties": {
        "repository": { "type": "string", "minLength": 1 },
        "tag": { "type": "string" },
        "pullPolicy": { "enum": ["Always", "IfNotPresent", "Never"] }
      }
    },
    "message": { "type": "string", "minLength": 1, "maxLength": 200 },
    "env": {
      "type": "object",
      "propertyNames": { "pattern": "^[A-Za-z_][A-Za-z0-9_]*$" },
      "additionalProperties": { "type": ["string", "number", "boolean"] }
    }
  }
}
```

| Keyword | Catches | Real error from Helm 4 |
| --- | --- | --- |
| `"type": "integer", "minimum": 1` | `replicaCount: 0` | `at '/replicaCount': minimum: got 0, want 1` |
| `"type": "string"` on `tag` | `--set image.tag=2`, `tag: 1.30` | `at '/image/tag': got number, want string` |
| `"additionalProperties": false` on `image` | Typos such as `image.tags` | `at '/image': additional properties 'tags' not allowed` |
| `"enum"` | `pullPolicy: always` (wrong case) | `at '/image/pullPolicy': value must be one of 'Always', 'IfNotPresent', 'Never'` |
| `propertyNames` | Env var names Kubernetes would reject | `invalid propertyName '1BAD'` |

All violations are reported at once, grouped by chart, so a user fixes everything in one pass:

```text
Error: values don't meet the specifications of the schema(s) in the following chart(s):
hello-web:
- at '/image': additional properties 'tags' not allowed
- at '/replicaCount': minimum: got 0, want 1
```

Design rules:

- **Do not set `additionalProperties: false` at the top level.** When your chart is used as a subchart, Helm injects `global` into its values, and a strict root rejects it. Be strict inside well-defined objects such as `image` instead.
- **Avoid remote `$ref`s.** Helm fetches `http(s)` references at validation time, so an offline or air-gapped render fails. Inline the definitions or vendor them.
- **Keep the schema and `values.yaml` in step.** The unit tests in [`tests/schema_test.yaml`](charts/hello-web/tests/schema_test.yaml) assert that bad values fail, so a schema that silently stops checking breaks the build.
- `--skip-schema-validation` exists for emergencies. Using it routinely means the schema is wrong.

### 3.3 Dependencies: Chart.yaml, Chart.lock and charts/

A chart declares other charts it needs under `dependencies`. Helm resolves them into `.tgz` archives inside the parent's `charts/` directory, and renders them together as one release.

```yaml
# Chart.yaml of an umbrella chart "shop"
apiVersion: v2
name: shop
version: 1.0.0
dependencies:
  - name: hello-web
    version: "~0.1.0"                     # SemVer range: >=0.1.0 <0.2.0
    repository: "oci://ghcr.io/example/charts"
    alias: storefront                     # install under a different name
    condition: storefront.enabled         # parent value that switches it on or off
  - name: hello-web
    version: "~0.1.0"
    repository: "oci://ghcr.io/example/charts"
    alias: admin
    condition: admin.enabled
  - name: postgresql-lite
    version: "2.x"
    repository: "https://charts.example.com/stable"
    tags: [database]                      # switched by tags.database in values
```

```mermaid
sequenceDiagram
    participant D as Developer
    participant H as helm dependency update
    participant R as Repo / OCI registry
    participant F as Parent chart dir
    D->>H: helm dependency update ./shop
    H->>R: resolve each version range to the newest match
    R-->>H: hello-web 0.1.3, postgresql-lite 2.4.0
    H->>F: download archives into charts/
    H->>F: write Chart.lock (exact versions + digest)
    D->>F: commit Chart.yaml and Chart.lock
    Note over D,F: CI runs helm dependency build: uses Chart.lock exactly
```

| Command | Reads | Writes | Use it |
| --- | --- | --- | --- |
| `helm dependency update` | `Chart.yaml` ranges | `charts/*.tgz`, `Chart.lock` | When you change dependencies or want newer matching versions |
| `helm dependency build` | `Chart.lock` | `charts/*.tgz` | In CI and Docker builds: reproducible, no surprise upgrades |
| `helm dependency list` | Both | Nothing | Shows status: `ok`, `missing`, `wrong version` |

| `repository:` form | Example | Notes |
| --- | --- | --- |
| OCI | `oci://ghcr.io/org/charts` | No `helm repo add` needed; authenticate with `helm registry login`. Preferred. |
| HTTPS repo URL | `https://charts.example.com/stable` | Works without `helm repo add`: Helm fetches the index as an "unmanaged" repository. Add it when you need credentials or a shared cache. |
| Repo alias | `"@example"` | Refers to a repo name in your local `repositories.yaml`. Breaks on machines without that alias. |
| Local path | `file://../common` | For charts in the same git repo. The script in [`examples/05-dependencies/deps.sh`](examples/05-dependencies/deps.sh) uses this form. |

`condition` takes one or more comma-separated value paths; the first path that exists wins, and it overrides `tags`. When both are absent, the dependency is always enabled. Should you commit `charts/*.tgz`? For OCI and HTTP dependencies, no: commit `Chart.lock` and run `helm dependency build` (the repo's `.gitignore` ignores `charts/*/charts/`). Vendoring archives only makes sense for air-gapped builds.

### 3.4 Subchart Values, Globals and import-values

Values flow **down** only. A parent configures a subchart by nesting values under the subchart's name, or its alias. A subchart cannot see its parent's values, except `global`.

```mermaid
flowchart TD
    P["Parent values.yaml"] -->|"storefront: {...}"| S1["storefront subchart sees .Values.message, .Values.replicaCount"]
    P -->|"admin: {...}"| S2["admin subchart"]
    P -->|"global: {...}"| S1
    P -->|"global: {...}"| S2
    S1 -.->|"exports + import-values (opt-in)"| P
```

```yaml
# shop/values.yaml
global:
  imageRegistry: registry.internal.example
storefront:
  enabled: true
  message: "Welcome to the shop"
  replicaCount: 3
admin:
  enabled: false
  message: "Staff only"
  replicaCount: 1
```

What [`examples/05-dependencies/deps.sh`](examples/05-dependencies/deps.sh) proves with two aliased copies of hello-web:

| Behaviour | Evidence in the rendered output |
| --- | --- |
| An alias becomes the subchart's `.Chart.Name` | Objects are named `shop-storefront`, not `shop-hello-web` |
| Parent values under the alias key reach the subchart | `<h1>Welcome to the shop</h1>` |
| `condition: admin.enabled=false` drops the whole subchart | No `shop-admin` objects; `--set admin.enabled=true` adds them |
| The subchart's schema still applies | `--set storefront.replicaCount=0` fails with the schema error |

`global` values are copied into every subchart's `.Values.global`, which is the standard way to share an image registry, a cluster domain or common labels. To pass data **up**, a subchart lists values under `exports` and the parent opts in:

```yaml
# child chart values.yaml
exports:
  connection:
    port: 5432

# parent Chart.yaml
dependencies:
  - name: postgresql-lite
    version: "2.x"
    repository: "oci://ghcr.io/example/charts"
    import-values:
      - connection                       # parent gets .Values.port
      - child: service.labels            # or map any child path...
        parent: databaseLabels           # ...to a parent key
```

Umbrella charts are convenient for demos and tightly coupled components. For independently released services they turn every deploy into a deploy of everything; Stage 6 compares them with one release per service under GitOps.

### 3.5 Library Charts

A library chart has `type: library`. It contains only named templates, renders nothing on its own and cannot be installed. Many charts in an organisation can depend on it to share naming, labels and security defaults.

```yaml
# charts/platform-lib/Chart.yaml
apiVersion: v2
name: platform-lib
type: library
version: 1.4.0
```

```yaml
# charts/platform-lib/templates/_labels.tpl
{{- define "platform-lib.labels" -}}
app.kubernetes.io/name: {{ .Chart.Name }}
app.kubernetes.io/instance: {{ .Release.Name }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
platform.example.com/team: {{ required "global.team is required" .Values.global.team }}
{{- end }}

{{- define "platform-lib.podSecurity" -}}
runAsNonRoot: true
seccompProfile:
  type: RuntimeDefault
{{- end }}
```

```yaml
# charts/orders/Chart.yaml
dependencies:
  - name: platform-lib
    version: "~1.4.0"
    repository: "oci://ghcr.io/example/charts"

# charts/orders/templates/deployment.yaml
metadata:
  labels:
    {{- include "platform-lib.labels" . | nindent 4 }}
spec:
  template:
    spec:
      securityContext:
        {{- include "platform-lib.podSecurity" . | nindent 8 }}
```

| | Copy-paste helpers | Library chart | Starter-style `helm create` scaffold |
| --- | --- | --- | --- |
| Change once, apply everywhere | No | Yes, by bumping the dependency | No |
| Each chart readable on its own | Yes | Partly; readers must open the library | Yes |
| Risk | Drift between charts | One bad release breaks every consumer: version it strictly and unit-test it | Drift |
| Good for | One or two charts | A platform team serving many service teams (Masterclass M3) | Getting started |

Note that the library's templates run with the **consumer's** context: `.Chart.Name` above is the consuming chart's name, not `platform-lib`.

### 3.6 Chart Tests with helm test

A chart test is a Pod (or Job) in `templates/` annotated with `"helm.sh/hook": test`. It is not created on install or upgrade; `helm test` creates it, waits for it to finish, and reports success if the container exits 0. The starter's test fetches the page through the Service:

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: {{ include "hello-web.fullname" . }}-test-connection
  annotations:
    "helm.sh/hook": test
    "helm.sh/hook-delete-policy": before-hook-creation,hook-succeeded
spec:
  restartPolicy: Never
  securityContext:
    runAsNonRoot: true
    runAsUser: 65534
    seccompProfile:
      type: RuntimeDefault
  containers:
    - name: wget
      image: busybox:1.37
      command: ["sh", "-c"]
      args:
        - wget -qO- -T 5 http://{{ include "hello-web.fullname" . }}:{{ .Values.service.port }}/ | grep -q "<h1>"
```

```bash
helm test demo -n web --logs              # print the test pod's logs
helm test demo -n web --filter name=demo-hello-web-test-connection
helm template demo charts/hello-web --skip-tests   # leave test pods out of the render
```

| Line / API | Role | What happens at runtime |
| :--- | :--- | :--- |
| `"helm.sh/hook": test` | Marks the object as a test hook | Excluded from install/upgrade; created only by `helm test` |
| `before-hook-creation` | Delete policy | A leftover pod from the previous run is deleted first, avoiding `already exists` |
| `hook-succeeded` | Delete policy | The pod is removed after it passes; failed pods stay for debugging |
| `restartPolicy: Never` | Pod spec | A failed check fails once instead of restarting forever |
| `wget ... \| grep -q "<h1>"` | The assertion | Exit code 0 only if the Service routes to a pod serving the page |

`helm test` checks a real cluster, so it is slow and needs one. It belongs at the end of the pipeline (the CI `cluster` job), not as the main safety net. Older charts may use `test-success`, a deprecated alias of `test`.

### 3.7 Unit Testing with helm-unittest

helm-unittest renders templates in-process and asserts on the resulting YAML documents, with no cluster. Suites are YAML files in the chart's `tests/` directory named `*_test.yaml`. The starter has 25 tests in three suites.

```bash
# Helm 4 verifies plugin signatures by default; git sources need --verify=false.
helm plugin install https://github.com/helm-unittest/helm-unittest.git --version v1.2.1 --verify=false
helm unittest charts/hello-web
```

```text
### Chart [ hello-web ] charts/hello-web

 PASS  deployment                                charts/hello-web/tests/deployment_test.yaml
 PASS  optional resources and the page content   charts/hello-web/tests/resources_test.yaml
 PASS  values.schema.json rejects bad input      charts/hello-web/tests/schema_test.yaml

Charts:      1 passed, 1 total
Test Suites: 3 passed, 3 total
Tests:       25 passed, 25 total
```

A test from [`tests/deployment_test.yaml`](charts/hello-web/tests/deployment_test.yaml):

```yaml
suite: deployment
templates:
  - templates/deployment.yaml
  - templates/configmap.yaml
release:
  name: demo
  namespace: web
tests:
  - it: renders env vars sorted by name, with every value quoted
    template: templates/deployment.yaml
    set:
      env:
        ZETA: last
        ALPHA: 1
    asserts:
      - equal:
          path: spec.template.spec.containers[0].env
          value:
            - name: ALPHA
              value: "1"
            - name: ZETA
              value: last
```

| Key | Role |
| --- | --- |
| `templates` | Files the suite may render. `deployment.yaml` includes `configmap.yaml` for its checksum, so both are listed. |
| `release` | `.Release.Name` and `.Release.Namespace` for every test in the suite |
| `it` | The test name printed on failure |
| `template` | Which rendered file the assertions apply to |
| `set` / `values` | Inline overrides, or paths to values files |
| `asserts` | A list of assertions; all must pass |

| Assertion | Checks | Starter test that uses it |
| --- | --- | --- |
| `equal` / `notEqual` | Value at a path | Image tag defaults to `appVersion` |
| `exists` / `notExists` | Key present or absent | No `spec.replicas` when the HPA is on |
| `matchRegex` | String matches | Checksum is 64 hex characters; HTML is escaped |
| `contains` | List contains an item | `capabilities.drop` contains `ALL` |
| `isKind`, `hasDocuments` | Kind, number of documents | ServiceAccount skipped when `create: false` |
| `failedTemplate` | Render fails, optionally with `errorPattern` | Schema rejects `replicaCount: 0`; `fail` on bad HPA bounds |
| `matchSnapshot` | Whole document equals a stored snapshot | Not used: snapshots catch every change, wanted or not, and train people to run `-u` blindly |

Write tests for behaviour, not for YAML you just typed: conditionals, naming rules, defaults that fall back, escaping, schema rejections and anything that broke before.

### 3.8 Linting and Schema Validation in CI

Three cheap checks run before any cluster is involved. [`examples/00-chart-checks/checks.sh`](examples/00-chart-checks/checks.sh) runs all three, and the CI `test` job runs that script.

```bash
# 1. Chart structure, templates and schema with default values. --strict turns warnings into failures.
helm lint --strict charts/hello-web

# 2. Lint again with every optional feature switched on, so conditional templates are exercised.
helm lint --strict charts/hello-web \
  --set autoscaling.enabled=true \
  --set httpRoute.enabled=true --set 'httpRoute.parentRefs[0].name=shared-gateway'

# 3. Validate rendered objects against Kubernetes and CRD schemas.
helm template demo charts/hello-web --set autoscaling.enabled=true \
  --set httpRoute.enabled=true --set 'httpRoute.parentRefs[0].name=shared-gateway' \
  | kubeconform -strict -summary \
      -schema-location default \
      -schema-location 'https://raw.githubusercontent.com/datreeio/CRDs-catalog/main/{{.Group}}/{{.ResourceKind}}_{{.ResourceAPIVersion}}.json'
# Summary: 7 resources found parsing stdin - Valid: 7, Invalid: 0, Errors: 0, Skipped: 0
```

| Check | Catches | Misses |
| --- | --- | --- |
| `helm lint --strict` | Template and YAML errors, schema violations, missing metadata | Wrong field names inside valid YAML (`contianers:`) |
| helm-unittest | Behaviour of conditionals, names, defaults, failures | Whether Kubernetes accepts the objects |
| kubeconform `-strict` | Unknown or mistyped fields, wrong `apiVersion` for a Kubernetes version (`-kubernetes-version 1.34.0`) | Admission policies, webhooks, quotas |
| `helm install --dry-run=server` | Everything the API server and admission chain reject | Runtime problems (image pull, probes) |
| `helm install --wait` + `helm test` on kind | Runtime readiness and connectivity | Production-only differences (cloud LBs, real data) |

The `-schema-location` pattern lets kubeconform find CRD schemas, here the Gateway API `HTTPRoute`, from a community catalogue. Without it, CRD-based objects fail with `could not find schema for HTTPRoute`; `-ignore-missing-schemas` skips them instead, at the cost of not checking them.

### 3.9 Packaging, Versioning and Chart Repositories

`helm package` turns a chart directory into `<name>-<version>.tgz`, leaving out everything `.helmignore` matches.

```bash
helm package charts/hello-web -d dist                     # dist/hello-web-0.1.0.tgz
helm package charts/hello-web -d dist --version 0.2.0-rc.1 --app-version 1.29.3
helm package charts/umbrella -d dist --dependency-update  # resolve dependencies first
helm show chart dist/hello-web-0.1.0.tgz                   # metadata from the archive
tar -tzf dist/hello-web-0.1.0.tgz                          # exactly what ships
```

`.helmignore` uses glob rules similar to `.gitignore`, with two differences that bite: `**` is not supported, and a rule without a leading slash matches at any depth. The starter originally excluded its unit tests with `tests/`, which also removed `templates/tests/` and silently dropped the `helm test` pod from every render. The fix is to anchor the rule to the chart root:

```text
# helm-unittest suites are for development only. The leading slash anchors
# the rule to the chart root; a bare "tests/" would also drop templates/tests/.
/tests/
```

Helm 4 packages reproducibly: the same sources and the same `SOURCE_DATE_EPOCH` produce a byte-identical archive, so the digest in `index.yaml` or an OCI manifest only changes when the chart does. [`examples/06-package-and-index/package.sh`](examples/06-package-and-index/package.sh) packages twice into different directories and compares SHA-256 sums.

A classic chart repository is nothing more than static files: `index.yaml` plus the archives. `helm repo index` writes the index:

```bash
helm repo index dist                                   # relative URLs: hello-web-0.1.0.tgz
helm repo index dist --url https://charts.example.com  # absolute URLs
helm repo index dist --merge old-index.yaml            # keep entries for older versions
```

```yaml
apiVersion: v1
entries:
  hello-web:
    - apiVersion: v2
      appVersion: "1.29"
      created: "2026-01-01T00:00:00Z"
      digest: 3f4c...e91a
      name: hello-web
      urls:
        - hello-web-0.1.0.tgz
      version: 0.1.0
generated: "2026-11-03T10:00:00Z"
```

This repository's [`Dockerfile`](Dockerfile) builds exactly that: its `test` stage runs every check in this guide, packages the chart with a fixed `SOURCE_DATE_EPOCH`, runs `helm repo index`, and the runtime stage serves the result from unprivileged nginx on port 8080 ([`docker/nginx.conf`](docker/nginx.conf) disables caching of `index.yaml` and caches archives forever, since a published version never changes).

```bash
docker build -t learn-helm .
docker run --rm -d -p 8080:8080 --name charts learn-helm
helm repo add learn-helm http://localhost:8080
helm search repo learn-helm
# NAME                   CHART VERSION  APP VERSION  DESCRIPTION
# learn-helm/hello-web   0.1.0          1.29         A small, hardened web server chart ...
helm install demo learn-helm/hello-web --version 0.1.0 -n web --create-namespace
```

| Distribution option | Pros | Cons |
| --- | --- | --- |
| Static HTTP repo (nginx, S3, GitHub Pages) | Trivial to host; works with every Helm version | `index.yaml` grows forever and is downloaded whole on every `helm repo update`; no native signing beyond provenance files |
| OCI registry | Same auth, replication and retention as images; digests; cosign signatures | Not searchable through `helm search` |
| Git repo consumed by GitOps | No packaging step | No immutable versions unless you tag; every consumer renders from source |

Stage 5 moves the starter to an OCI registry with signatures.

### 3.10 Pitfalls

| Pitfall | Symptom | Fix |
| --- | --- | --- |
| Not bumping `version` | `helm dependency build` digest mismatch, stale caches, two different archives called `0.1.0` | Bump on every change; enforce in CI by comparing with the published index. |
| `additionalProperties: false` at the schema root | Chart fails as a subchart: `additional properties 'global' not allowed` | Be strict inside objects, not at the root. |
| `.helmignore` rule `tests/` | `helm test` finds no tests; test pod missing from `helm template` | Anchor it: `/tests/`. |
| `**` in `.helmignore` | `double-star (**) syntax is not supported` | Use single-level globs or anchored directories. |
| `helm dependency update` in CI | Builds pick up a new subchart version nobody reviewed | Commit `Chart.lock`; CI runs `helm dependency build`. |
| Private HTTPS dependency without credentials | `401 Unauthorized` while fetching the repository's `index.yaml` | `helm repo add NAME URL --username ... --password-stdin` in CI, or switch to `oci://` with `helm registry login`. |
| Subchart expects parent values | Template reads `.Values.parentThing` and gets nil | Pass data down under the subchart key or `global`. |
| Two subcharts define the same helper name | One silently overrides the other | Prefix helper names with the chart name. |
| Snapshot tests everywhere | Every change needs `helm unittest -u`, reviews rubber-stamp snapshots | Assert on behaviour; snapshot only stable, critical documents. |
| Remote `$ref` in the schema | Offline `helm template` fails fetching the schema | Inline the definitions. |
| Packaging with `charts/` from a dev machine | Archive ships a stale local subchart | Package in CI from a clean checkout after `helm dependency build`. |

### 3.11 Best Practices

- **Ship a `values.schema.json` with every chart**: it turns the most common support question ("why does my value do nothing?") into an immediate error.
- **Test in layers: lint, unit, schema, cluster**: each layer is ten times cheaper than the next and catches different bugs.
- **Commit `Chart.lock`, build dependencies from it**: reproducible builds, reviewed upgrades.
- **Prefer OCI dependencies**: no repository aliases to configure on every machine.
- **Keep library charts small and strictly versioned**: every consumer upgrades when you publish.
- **Package in CI, never by hand**: the archive should come from a clean, tested commit.
- **Check archive contents** with `tar -tzf`: `.helmignore` mistakes are silent.

### 3.12 Hands-on Exercise

Turn the starter into a dependency of an umbrella chart and add a guard test:

1. Create `charts/shop` with `Chart.yaml` depending on `hello-web` twice (`alias: storefront` and `alias: admin`, each with a `condition`) using `repository: "file://../hello-web"`.
2. Run `helm dependency update charts/shop` and check that `Chart.lock` exists.
3. Render with `--set admin.enabled=true` and confirm objects named `shop-storefront` and `shop-admin`.
4. Add a helm-unittest case to `hello-web` asserting that `--set image.pullPolicy=always` fails with `errorPattern: pullPolicy`.

Expected output: two Deployments in the render, `helm unittest charts/hello-web` reports 26 passed tests, and `tar -tzf` of the packaged umbrella lists `shop/charts/hello-web-0.1.0.tgz`. The reference solution for steps 1-3 is [`examples/05-dependencies/deps.sh`](examples/05-dependencies/deps.sh); [`tests/schema_test.yaml`](charts/hello-web/tests/schema_test.yaml) shows the `failedTemplate` pattern for step 4.

[Back to top ⤴️](#-table-of-contents)

---

## 4. Stage 4: Release Lifecycle: Hooks, Upgrades, Rollbacks & Server-Side Apply

What happens between `helm upgrade` and "deployed", and how to keep it safe. Prerequisite: Stage 3. This stage covers hook kinds, weights and delete policies; Helm 3's three-way merge versus Helm 4's server-side apply and field ownership; the `hookOnly`, `watcher` and `legacy` wait strategies; `--rollback-on-failure` and `--cleanup-on-fail`; recovering releases stuck in `pending-upgrade`; stable generated secrets with `lookup`; CRD install and upgrade rules; and adopting existing objects with `--take-ownership`.

[Back to top ⤴️](#-table-of-contents)

---

## 5. Stage 5: Distribution & Supply Chain: OCI Registries, Signing & Secrets

How charts travel from CI to clusters you trust. Prerequisite: Stage 4. This stage covers `helm push` and `helm registry login` against GHCR, ECR, ACR and Harbor; tag versus digest references; provenance files and `helm verify`; cosign signatures and verification in admission; SBOMs and image lists for charts; least-privilege RBAC for the identity that runs Helm; and keeping secrets out of values with External Secrets, SOPS and sealed secrets.

[Back to top ⤴️](#-table-of-contents)

---

## 6. Stage 6: Helm at Scale: GitOps, Multi-Environment Delivery & Troubleshooting

Running Helm across many services, environments and clusters. Prerequisite: Stage 5. This stage covers Argo CD and Flux `HelmRelease` rendering models and their differences from the CLI; helmfile; layering values per environment and region; post-renderer plugins for last-mile patches; drift detection with helm-diff; performance of very large releases; and a troubleshooting playbook for failed, stuck and partially applied releases.

[Back to top ⤴️](#-table-of-contents)

---

## M1. Masterclass: Helm 4 Plugins: CLI, Getter, Post-Renderer and WebAssembly

The Helm 4 plugin architecture from the inside: `plugin.yaml` types, the subprocess and Wasm runtimes, signature verification, and a worked post-renderer plugin.

[Back to top ⤴️](#-table-of-contents)

---

## M2. Masterclass: Server-Side Apply, Field Ownership and kstatus Readiness

How Helm 4 applies objects and decides that a release is ready: managed fields, conflict handling, the migration path for Helm 3 releases, and readiness of custom resources.

[Back to top ⤴️](#-table-of-contents)

---

## M3. Masterclass: A Library-Chart Platform for Many Teams

Designing, versioning and testing a shared library chart that dozens of service charts depend on, with contract tests and staged rollouts of library upgrades.

[Back to top ⤴️](#-table-of-contents)

---

## M4. Masterclass: The Helm Go SDK

Embedding Helm in Go tools and operators with `helm.sh/helm/v4`: action configuration, rendering, installing and reading release history programmatically.

[Back to top ⤴️](#-table-of-contents)

---

## M5. Masterclass: Flagship Blueprint: A Signed, GitOps-Delivered Platform Release

An end-to-end build that uses the whole guide: library chart, service charts with schemas and tests, OCI publishing with signatures, and promotion through environments with GitOps.

[Back to top ⤴️](#-table-of-contents)

---

## 7. Stage 7: Staff Helm Platform Engineer Interview Handbook & Cheatsheet

Interview questions for engineers who design charts and run Helm for an organisation, grouped into core concepts, internals and performance, architecture and design, and production scenarios, followed by a one-page cheatsheet.

### 7.5 Staff Cheatsheet

| Need | Helm answer | Gotcha |
| --- | --- | --- |
| Idempotent deploy from CI | `helm upgrade --install NAME CHART --version X -n NS -f values.yaml --wait=watcher --timeout 5m` | Without `--version` you deploy whatever is newest today. |
| See what would change | `helm upgrade ... --dry-run=server`, or the helm-diff plugin | `--dry-run=client` skips API validation and `lookup`. |
| Roll back | `helm rollback NAME REV --wait` | Creates a new revision; does not restore volume data. |
| Undo a failed upgrade automatically | `--rollback-on-failure` (was `--atomic`) | Implies waiting; set a realistic `--timeout`. |
| Effective values of a release | `helm get values NAME --all` | Without `--all` you see only user overrides. |
| What Helm applied | `helm get manifest NAME [--revision N]` | Not the live state; compare with `kubectl diff`. |
| Find stuck releases | `helm list -A --pending --failed` | Plain `helm list` hides them. |
| Render offline | `helm template NAME CHART --kube-version 1.34.0 --api-versions group/version/Kind` | `lookup` returns empty; `.Capabilities` are defaults. |
| Numeric-looking string | `--set-string image.tag=2` | `--set` makes it an integer. |
| Delete a default key | `--set key=null` | Lists replace, maps merge. |
| Root context inside `range`/`with` | `$.Release.Name` | `.Release` there fails with `nil pointer evaluating`. |
| Restart pods when config changes | `checksum/config: {{ include (print $.Template.BasePath "/cm.yaml") . \| sha256sum }}` | Never hash anything that changes per upgrade. |
| Fail with a message | `{{ required "x is required" .Values.x }}`, `{{ fail "msg" }}` | `required` lets empty lists and maps through. |
| Validate values | `values.schema.json` | No `additionalProperties: false` at the root (breaks `global`). |
| Reproducible dependencies | Commit `Chart.lock`; CI runs `helm dependency build` | `update` re-resolves ranges. |
| Unit tests | `helm unittest CHART` (plugin, `--verify=false` for git installs on Helm 4) | Test behaviour, not snapshots. |
| Reproducible archive | `SOURCE_DATE_EPOCH=... helm package CHART` | `.helmignore` rules without `/` match at any depth. |
| Release record | Secret `sh.helm.release.v1.NAME.vREV`, type `helm.sh/release.v1` | Contains every value: restrict Secret reads. |

[Back to top ⤴️](#-table-of-contents)

---

## 🧪 Example Projects

| Project | Builds on | What you practise | Stretch goal |
| --- | --- | --- | --- |
| [hello-web starter chart](charts/hello-web) (in this repo) | [Stage 1](#1-stage-1-foundations-charts-releases--the-helm-cli)-[Stage 3](#3-stage-3-chart-development-schemas-dependencies-testing--packaging) | Helpers, conditionals, schema, helm-unittest, `helm test`, packaging into a served repository | Add a PodDisruptionBudget and a NetworkPolicy, each behind a value, with unit tests |
| Umbrella "shop" chart | [3.3](#33-dependencies-chartyaml-chartlock-and-charts), [3.4](#34-subchart-values-globals-and-import-values) | Aliased dependencies, conditions, globals, `Chart.lock` | Add a database subchart and pass its Service name to the web tier through `import-values` |
| Organisation library chart | [3.5](#35-library-charts), [2.7](#27-named-templates-and-_helperstpl) | `type: library`, shared labels and security contexts, strict versioning | Migrate two existing charts to it without changing their rendered output (diff before and after) |
| Config-file chart for a reverse proxy | [2.8](#28-working-with-files-inside-a-chart), [2.2](#22-built-in-objects) | `.Files.Glob`, `AsConfig`, checksum annotations | Let users add extra config files through values while keeping the chart's own files read-only |
| Chart CI pipeline | [3.8](#38-linting-and-schema-validation-in-ci), [3.7](#37-unit-testing-with-helm-unittest) | lint, unittest, kubeconform, kind install with `helm test` | Fail the build when `version` was not bumped relative to the published index |
| Static chart repository | [3.9](#39-packaging-versioning-and-chart-repositories) | `helm package`, `helm repo index --merge`, caching headers | Publish to object storage with a CDN and keep `index.yaml` uncached |
| Values-type hardening | [2.3](#23-values-files-flags-and-precedence), [3.2](#32-validating-values-with-valuesschemajson) | `--set` versus `--set-string`, JSON Schema `enum`, `propertyNames`, `additionalProperties` | Generate a values reference table from the schema in CI |
| Release forensics drill | [1.9](#19-inspecting-releases-list-status-get-and-history), [1.2](#12-architecture-a-client-that-stores-releases-in-the-cluster) | `helm get`, `helm history`, decoding release Secrets with `jq` | Write a script that prints a diff between any two revisions of any release |

## 📝 Cheat Sheets

### CLI / Commands

```bash
# Repositories and registries
helm repo add NAME URL && helm repo update
helm search repo NAME --versions
helm search hub KEYWORD
helm registry login HOST
helm show values CHART --version X          # also: show chart, show readme, show all
helm pull CHART --version X --untar

# Install and change releases
helm install NAME CHART -n NS --create-namespace --version X -f values.yaml
helm upgrade --install NAME CHART -n NS --version X -f values.yaml --wait=watcher --timeout 5m
helm upgrade NAME CHART --reset-then-reuse-values --set key=value
helm rollback NAME REV -n NS --wait
helm uninstall NAME -n NS [--keep-history]
helm test NAME -n NS --logs

# Inspect releases
helm list -A [--all|--pending|--failed]
helm status NAME -n NS
helm history NAME -n NS [-o json]
helm get values|manifest|hooks|notes|metadata NAME [--revision N] [--all]

# Develop charts
helm create NAME
helm lint --strict CHART [-f values.yaml]
helm template NAME CHART [-s templates/x.yaml] [--debug] [--skip-tests]
helm install NAME CHART --dry-run=server
helm dependency update|build|list CHART
helm package CHART -d dist [--version V] [--app-version A]
helm repo index dist [--url URL] [--merge index.yaml]
helm push dist/CHART-V.tgz oci://HOST/PATH

# Plugins and environment
helm plugin install URL [--version V] [--verify=false]
helm plugin list
helm env
helm version
```

### Template Syntax Quick Reference

| Task | Code |
| --- | --- |
| Read a value with a fallback | `{{ .Values.tag \| default .Chart.AppVersion }}` |
| Require a value | `{{ required "image.repository is required" .Values.image.repository }}` |
| Quote a string | `{{ .Values.name \| quote }}` |
| Insert a YAML block | `{{- toYaml .Values.resources \| nindent 12 }}` |
| Optional block | `{{- with .Values.nodeSelector }}nodeSelector: {{- toYaml . \| nindent 8 }}{{- end }}` |
| Loop over a map | `{{- range $k, $v := .Values.env }}- name: {{ $k }}{{- end }}` |
| Root context in a loop | `{{ $.Release.Name }}` |
| Call a helper | `{{ include "mychart.fullname" . }}` |
| Helper with parameters | `{{ include "mychart.env" (dict "root" $ "vars" .Values.env) }}` |
| Check an API exists | `{{ if .Capabilities.APIVersions.Has "policy/v1/PodDisruptionBudget" }}` |
| Version check | `{{ if semverCompare ">=1.31-0" .Capabilities.KubeVersion.Version }}` |
| Embed a file | `{{ .Files.Get "files/app.conf" \| nindent 4 }}` |
| Render a value as a template | `{{ tpl .Values.annotationTemplate . }}` |
| Stop with an error | `{{ fail "minReplicas must be <= maxReplicas" }}` |
| Hash for rollouts | `{{ include (print $.Template.BasePath "/configmap.yaml") . \| sha256sum }}` |
| Name-safe truncation | `{{ printf "%s-%s" .Release.Name .Chart.Name \| trunc 63 \| trimSuffix "-" }}` |

## 📚 Resources

- [Helm documentation](https://helm.sh/docs/)
- [Helm 4 overview and changes](https://helm.sh/docs/overview/)
- [Chart template guide](https://helm.sh/docs/chart_template_guide/)
- [Chart best practices](https://helm.sh/docs/chart_best_practices/)
- [Helm release notes](https://github.com/helm/helm/releases)
- [Helm blog](https://helm.sh/blog/)
- [Helm Improvement Proposals (HIPs)](https://github.com/helm/community/tree/main/hips)
- [Helm source repository](https://github.com/helm/helm)
- [Sprig function documentation](https://masterminds.github.io/sprig/)
- [Go text/template package](https://pkg.go.dev/text/template)
- [Artifact Hub](https://artifacthub.io/)

## 🤝 Contributing

Contributions are welcome. Read the [contributing guide](https://github.com/TheLearningHubOrg/.github/blob/main/CONTRIBUTING.md) and the [code of conduct](https://github.com/TheLearningHubOrg/.github/blob/main/CODE_OF_CONDUCT.md) before you open a pull request. Commit messages follow [Conventional Commits](https://www.conventionalcommits.org/), which drive the automated changelog.

## 📄 License

This project is licensed under the MIT License. See the [LICENSE](LICENSE) file for details.

## 🙏 Acknowledgments

- [Helm](https://helm.sh) and its maintainers
- [Kubernetes](https://kubernetes.io) and [kind](https://kind.sigs.k8s.io/), used for the cluster tests
- [helm-unittest](https://github.com/helm-unittest/helm-unittest), the unit-test runner for the starter chart
- [kubeconform](https://github.com/yannh/kubeconform) and the [CRDs catalog](https://github.com/datreeio/CRDs-catalog), used to validate rendered manifests
- [nginx-unprivileged](https://github.com/nginxinc/docker-nginx-unprivileged), the image the starter deploys and the Docker image serves charts from

## 🌐 Connect with me

- [Twitter](https://twitter.com/manthan_ank)
- [LinkedIn](https://www.linkedin.com/in/manthanank)
- [Facebook](https://www.facebook.com/manthanank/)
- [Instagram](https://www.instagram.com/manthan_ank/)
- [YouTube](https://www.youtube.com/@manthanank)
- [GitHub](https://github.com/manthanank)

## ☕ Support

If you like this learning repository and find it useful, consider buying me a coffee or sponsoring me through GitHub Sponsors. Your support helps me keep these guides up to date. Thank you!

[![Buy Me A Coffee](https://img.shields.io/badge/Buy%20Me%20a%20Coffee-donate-FFDD00?logo=buymeacoffee&logoColor=000)](https://www.buymeacoffee.com/manthanank)

[![Sponsor Me](https://img.shields.io/badge/Sponsor-GitHub-green?logo=github)](https://github.com/sponsors/manthanank)

---

Show your support by 🌟 the repository.
