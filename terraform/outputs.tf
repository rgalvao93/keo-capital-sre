# =============================================================================
# Outputs
# =============================================================================
# Sem outputs por enquanto: o state é consumido apenas pelo próprio pipeline
# do Terraform. Os IDs de monitors/SLOs são referenciados diretamente entre
# os recursos (ex.: slos.tf -> burn-rate.tf) e não precisam ser exportados.
# =============================================================================