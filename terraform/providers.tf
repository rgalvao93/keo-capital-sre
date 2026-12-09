# =============================================================================
# Provider — Datadog
# =============================================================================
# Fixa o provider oficial da Datadog na série 3.x, que cobre todos os recursos
# usados aqui: monitors, SLOs, dashboards JSON, synthetics e integrações.
#
# As credenciais chegam por variáveis sensíveis (no CI, via TF_VAR_* a partir
# dos secrets do GitHub). Nunca commitar terraform.tfvars com chaves reais —
# o .gitignore já exclui *.tfvars (ver README).
# =============================================================================

terraform {
  required_providers {
    datadog = {
      source  = "DataDog/datadog"
      version = "~> 3.0"
    }
  }
}

# `api_url` permite apontar para outro site/região da Datadog (ex.: datadoghq.eu)
# sem mexer nos demais arquivos.
provider "datadog" {
  api_key = var.datadog_api_key
  app_key = var.datadog_app_key
  api_url = var.datadog_api_url
}