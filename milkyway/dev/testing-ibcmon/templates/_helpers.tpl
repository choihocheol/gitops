{{- define "wayChart.name" -}}
{{- .Chart.Name | trunc 63 | trimSuffix "-" }}
{{- end }}

{{- define "wayChart.fullname" -}}
{{- if contains .Chart.Name .Release.Name }}
{{- .Release.Name | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- printf "%s-%s" .Chart.Name .Release.Name | trunc 63 | trimSuffix "-" }}
{{- end }}
{{- end }}

{{- define "wayChart.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end }}

{{- define "wayChart.labels" -}}
helm.sh/chart: {{ include "wayChart.chart" . }}
{{ include "wayChart.selectorLabels" . }}
{{- if .Values.app.version }}
app.kubernetes.io/version: {{ .Values.app.version | quote }}
{{- end }}
{{- end }}

{{- define "wayChart.selectorLabels" -}}
app.kubernetes.io/name: {{ include "wayChart.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}
