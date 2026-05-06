# Arquitetura dos projetos

```mermaid
flowchart LR
    A["Arquivo ERP: pedidos_erp.csv"] --> B["ETL Python"]
    B --> C["Validações de qualidade"]
    C --> D["SQLite analítico"]
    D --> E["CSVs para BI"]
    D --> F["Consultas de KPI"]
    G["SQL Server scripts"] --> H["Staging"]
    H --> I["DW: dimensões e fato"]
    I --> F
    J["Restore playbook"] --> K["Bases SQL Server, PostgreSQL, Oracle, Firebird"]
```

## Camadas

| Camada | Responsabilidade |
| --- | --- |
| Origem | Simula dados extraídos de um ERP. |
| Staging | Recebe dados brutos com pouca transformação. |
| Qualidade | Valida obrigatoriedade, duplicidade, status, datas e valores. |
| Analítica | Organiza dimensões, fato e métricas. |
| Consumo | Entrega consultas e CSVs para relatórios. |
