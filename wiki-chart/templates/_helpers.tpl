{{- define "wiki-chart.labels" -}}
app.kubernetes.io/name: wiki-service
app.kubernetes.io/instance: {{ .Release.Name }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end }}

{{- define "wiki-chart.fastapi.fullname" -}}
{{- printf "%s-%s" .Release.Name "wiki-service" | trunc 63 | trimSuffix "-" -}}
{{- end }}

{{- define "wiki-chart.postgres.fullname" -}}
{{- printf "%s-%s" .Release.Name "postgres" | trunc 63 | trimSuffix "-" -}}
{{- end }}
