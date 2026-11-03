{{/*
Files whose names start with "_" are not rendered as manifests. They hold
named templates that the other files call with `include`.
*/}}

{{/*
Chart name. Kubernetes names and label values are capped at 63 characters,
so every name helper truncates and strips a trailing dash left by the cut.
*/}}
{{- define "hello-web.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Full resource name: "<release>-<chart>", unless the release name already
contains the chart name (release "hello-web" gives "hello-web", not
"hello-web-hello-web"). fullnameOverride wins over both.
*/}}
{{- define "hello-web.fullname" -}}
{{- if .Values.fullnameOverride }}
{{- .Values.fullnameOverride | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- $name := default .Chart.Name .Values.nameOverride }}
{{- if contains $name .Release.Name }}
{{- .Release.Name | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- printf "%s-%s" .Release.Name $name | trunc 63 | trimSuffix "-" }}
{{- end }}
{{- end }}
{{- end }}

{{/*
"hello-web-0.1.0". "+" is legal in SemVer build metadata but not in labels.
*/}}
{{- define "hello-web.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Selector labels. These go into spec.selector, which is immutable on a
Deployment: never add a label here that can change between upgrades.
*/}}
{{- define "hello-web.selectorLabels" -}}
app.kubernetes.io/name: {{ include "hello-web.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}

{{/*
Common labels for every object the chart creates.
*/}}
{{- define "hello-web.labels" -}}
helm.sh/chart: {{ include "hello-web.chart" . }}
{{ include "hello-web.selectorLabels" . }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end }}

{{/*
ServiceAccount name: the full name when the chart creates the account,
otherwise whatever the user supplied (or "default").
*/}}
{{- define "hello-web.serviceAccountName" -}}
{{- if .Values.serviceAccount.create }}
{{- default (include "hello-web.fullname" .) .Values.serviceAccount.name }}
{{- else }}
{{- default "default" .Values.serviceAccount.name }}
{{- end }}
{{- end }}

{{/*
Container image reference. An empty tag falls back to the chart's appVersion.
*/}}
{{- define "hello-web.image" -}}
{{- printf "%s:%s" .Values.image.repository (default .Chart.AppVersion .Values.image.tag) }}
{{- end }}
