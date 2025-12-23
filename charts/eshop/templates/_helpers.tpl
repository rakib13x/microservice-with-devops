{{/* Helper template for common naming */}}
{{- define "eshop.fullname" -}}
{{- /* If called with a dict containing keys 'root' and 'name', use them. */ -}}
{{- if hasKey . "root" -}}
	{{- $root := .root -}}
	{{- $name := .name -}}
	{{- printf "%s-%s" $root.Release.Name $name | trunc 63 -}}
{{- else -}}
	{{- /* Otherwise assume '.' is the resource name and use top-level release */ -}}
	{{- printf "%s-%s" $.Release.Name . | trunc 63 -}}
{{- end -}}
{{- end -}}

