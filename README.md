# Coleção de Projetos de Dados

Conjunto de projetos independentes para estudo e demonstração prática de rotinas de dados: modelagem SQL, ETL, restauração de bancos, consultas analíticas e especificação de dashboards.

## Projetos

| Pasta | Nome do projeto | Objetivo | Tecnologias |
| --- | --- | --- | --- |
| `01-atlas-comercial-sql` | **Atlas Comercial SQL** | Criar uma base analítica no SQL Server para pedidos, clientes, produtos, faturamento e qualidade de dados. | SQL Server, T-SQL |
| `02-fluxo-pedidos-etl` | **Fluxo Pedidos ETL** | Ler um CSV de pedidos, validar dados, carregar SQLite e exportar arquivos tratados para análise. | Python, SQLite, Apache Hop blueprint |
| `03-sentinela-restore-db` | **Sentinela Restore DB** | Documentar e automatizar procedimentos de restauração de bases em diferentes bancos. | PowerShell, SQL Server, PostgreSQL, Oracle, Firebird |
| `04-farol-kpis` | **Farol KPIs** | Organizar consultas e especificações para relatórios e painéis de indicadores. | SQL, Power BI/Excel |

## Como começar

1. Abra a pasta do projeto que deseja executar.
2. Leia o `README.md` próprio daquela pasta.
3. Siga os comandos de execução descritos no projeto.

## Execução rápida do ETL

No PowerShell:

```powershell
cd .\02-fluxo-pedidos-etl
$env:PYTHONPATH = "src"
python -m fluxo_etl.run_pipeline --input data/raw/pedidos_erp.csv --db data/processed/pedidos_analytics.sqlite --export-dir data/processed
python -m unittest discover tests
```

## Publicação no GitHub

O repositório pode ser publicado como uma coleção de projetos de dados. Consulte o guia em [`docs/publicar_github.md`](docs/publicar_github.md).
