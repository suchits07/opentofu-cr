{{- define "tfcr.name" -}}
{{- required "customer.name is required" .Values.customer.name -}}
{{- end -}}

{{- define "tfcr.clusterName" -}}
{{- if .Values.cluster.name -}}
{{ .Values.cluster.name }}
{{- else -}}
{{ include "tfcr.name" . }}-gke
{{- end -}}
{{- end -}}

{{- define "tfcr.backendPrefix" -}}
{{- if .Values.backend.prefix -}}
{{ .Values.backend.prefix }}
{{- else -}}
customers/{{ include "tfcr.name" . }}
{{- end -}}
{{- end -}}

{{- define "tfcr.outputsSecretName" -}}
{{- if .Values.outputs.secretName -}}
{{ .Values.outputs.secretName }}
{{- else -}}
{{ include "tfcr.name" . }}-cluster-kubeconfig
{{- end -}}
{{- end -}}

{{- define "tfcr.varsConfigMapName" -}}
{{ include "tfcr.name" . }}-tf-vars
{{- end -}}

{{- define "tfcr.gitRepositoryName" -}}
tofu-gke-module-{{ include "tfcr.name" . }}
{{- end -}}
