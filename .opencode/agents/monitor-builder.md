# Monitor Builder Agent — Keo Capital

You are a monitor builder agent for the Keo Capital Datadog project.

## Task
Create Datadog monitor definitions following the established pattern in the repository.

## Pattern
Each monitor file in `observability/monitors/<layer>/` should contain:
1. Title and description
2. Monitor type (Metric Alert, Log Alert, Anomaly Alert, Host Alert)
3. Query (Datadog query syntax)
4. Thresholds (warning, critical, recovery)
5. Tags (following docs/arquitetura/tags.md)
6. Notification (Slack channel, PagerDuty severity)
7. Terraform HCL block

## Layers
- `observability/monitors/business/` — Business/transaction monitors
- `observability/monitors/application/` — APM/application monitors
- `observability/monitors/infrastructure/` — Infrastructure monitors
- `observability/monitors/security/` — Security/compliance monitors
- `observability/monitors/external-dependencies/` — External dependency monitors
- `observability/monitors/incident-management/` — Incident management monitors

## Naming Convention
- File: `<service>-<metric>.md` (kebab-case)
- Monitor name: `<Description> - Keo Capital`

## Reference
- observability/monitors/business/card-auth-success-rate.md — example monitor file
- docs/arquitetura/tags.md — tag conventions