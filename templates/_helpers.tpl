{{/*
Expand the name of the chart.
*/}}
{{- define "trivy-server.name" -}}
{{- .Chart.Name }}
{{- end }}

{{/*
Common labels
*/}}
{{- define "trivy-server.labels" -}}
helm.sh/chart: {{ .Chart.Name }}-{{ .Chart.Version }}
app.kubernetes.io/name: {{ include "trivy-server.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
app.kubernetes.io/version: {{ .Values.image.tag | default .Chart.AppVersion }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end }}

{{/*
Selector labels
*/}}
{{- define "trivy-server.selectorLabels" -}}
app.kubernetes.io/name: {{ include "trivy-server.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}
