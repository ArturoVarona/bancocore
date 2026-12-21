
# Diagrama entidad-relación - BancoCore

```mermaid
erDiagram
    persons ||--o| customers : identity
    persons ||--o| employees : identity
    persons ||--o{ users : access
    roles ||--o{ users : assigns

    customers ||--o{ guardian_links : guardian
    customers ||--o{ guardian_links : minor
    customers ||--o{ accounts : owns
    account_types ||--o{ accounts : classifies

    users ||--o{ operations : requests
    accounts o|--o{ operations : source
    accounts o|--o{ operations : target
    operations o|--o{ operations : original

    operations ||--o{ transactions : generates
    accounts ||--o{ transactions : records

    operations ||--o{ fund_holds : requires
    accounts ||--o{ fund_holds : retains

    operations ||--o| approvals : requires
    users o|--o{ approvals : decides

    roles ||--o{ operation_limits : defines
    account_types ||--o{ operation_limits : limits

    operations ||--o| service_payments : generates
    service_providers ||--o{ service_payments : receives

    users ||--o{ notifications : receives
    operations o|--o{ notifications : generates

    users o|--o{ audit_logs : performs
```
