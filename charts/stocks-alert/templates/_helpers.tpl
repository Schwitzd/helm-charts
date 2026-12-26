{{- define "stocks-alert.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{- define "stocks-alert.fullname" -}}
{{- if .Values.fullnameOverride -}}
{{- .Values.fullnameOverride | trunc 63 | trimSuffix "-" -}}
{{- else -}}
{{- $name := default .Chart.Name .Values.nameOverride -}}
{{- if contains $name .Release.Name -}}
{{- .Release.Name | trunc 63 | trimSuffix "-" -}}
{{- else -}}
{{- printf "%s-%s" .Release.Name $name | trunc 63 | trimSuffix "-" -}}
{{- end -}}
{{- end -}}
{{- end -}}

{{- define "stocks-alert.labels" -}}
app.kubernetes.io/name: {{ include "stocks-alert.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
helm.sh/chart: {{ printf "%s-%s" .Chart.Name .Chart.Version | quote }}
{{- end -}}

{{- define "stocks-alert.validate" -}}
{{- if empty .Values.cosmos.databaseName -}}
{{- fail "cosmos.databaseName is required" -}}
{{- end -}}
{{- if empty .Values.cosmos.containerName -}}
{{- fail "cosmos.containerName is required" -}}
{{- end -}}
{{- if empty .Values.ntfy.url -}}
{{- fail "ntfy.url is required" -}}
{{- end -}}
{{- if empty .Values.ntfy.topic -}}
{{- fail "ntfy.topic is required" -}}
{{- end -}}
{{- if and .Values.ntfy.auth.existingSecret .Values.ntfy.auth.token -}}
{{- fail "ntfy.auth.existingSecret and ntfy.auth.token are mutually exclusive; set only one" -}}
{{- end -}}
{{- if not (or .Values.ntfy.auth.existingSecret .Values.ntfy.auth.token) -}}
{{- fail "ntfy.auth.existingSecret or ntfy.auth.token must be set" -}}
{{- end -}}
{{- if and .Values.healthcheck.existingSecret .Values.healthcheck.url -}}
{{- fail "healthcheck.existingSecret and healthcheck.url are mutually exclusive; set only one" -}}
{{- end -}}
{{- $hasExisting := not (empty .Values.cosmos.auth.existingSecret) -}}
{{- $hasInline := not (empty .Values.cosmos.auth.connectionString) -}}
{{- if and $hasExisting $hasInline -}}
{{- fail "cosmos.auth.existingSecret and cosmos.auth.connectionString are mutually exclusive; set only one" -}}
{{- end -}}
{{- if not (or $hasExisting $hasInline) -}}
{{- fail "cosmos.auth.existingSecret or cosmos.auth.connectionString must be set" -}}
{{- end -}}
{{- end -}}

{{- define "stocks-alert.ntfySecretName" -}}
{{- printf "%s-ntfy" (include "stocks-alert.fullname" .) -}}
{{- end -}}

{{- define "stocks-alert.healthcheckSecretName" -}}
{{- printf "%s-healthcheck" (include "stocks-alert.fullname" .) -}}
{{- end -}}

{{- define "stocks-alert.cosmosSecretName" -}}
{{- printf "%s-cosmos" (include "stocks-alert.fullname" .) -}}
{{- end -}}
