# =============================================================================
# Root module — Keo Capital
# =============================================================================
# Ponto de entrada do Terraform. O módulo raiz não declara recursos: o
# Terraform carrega automaticamente todos os *.tf deste diretório, e cada um
# registra uma camada da observabilidade no Datadog.
#
# Ordem lógica das camadas:
#   providers.tf / variables.tf  -> configuração e credenciais
#   business.tf / application.tf / infrastructure.tf / security.tf
#   external-dependencies.tf / incident-management.tf -> monitors
#   slos.tf / burn-rate.tf       -> SLOs e alertas de error budget
#   dashboards.tf / synthetics.tf / integrations.tf   -> visualização, testes
#                                                        e notificações
#
# Os módulos reutilizáveis ficam em modules/ (ex.: modules/monitor).
# =============================================================================
