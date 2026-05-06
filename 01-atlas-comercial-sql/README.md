# Atlas Comercial SQL

Projeto em SQL Server que cria uma base analítica para pedidos comerciais. Ele organiza dados em camadas de staging, dimensões, fato, auditoria, views de relatório, procedures e verificações de qualidade.

## Objetivo

Transformar dados brutos de pedidos em uma estrutura pronta para análise de faturamento, ranking de clientes, mix de produtos e consistência da carga.

## Ordem de execução

Execute os scripts em um SQL Server local usando SSMS, Azure Data Studio ou `sqlcmd`:

```powershell
sqlcmd -S localhost -E -i sql/00_create_database.sql
sqlcmd -S localhost -E -i sql/01_schema.sql
sqlcmd -S localhost -E -i sql/02_seed.sql
sqlcmd -S localhost -E -i sql/03_load_dw.sql
sqlcmd -S localhost -E -i sql/04_views_relatorios.sql
sqlcmd -S localhost -E -i sql/05_quality_checks.sql
sqlcmd -S localhost -E -i sql/06_stored_procedures.sql
```

Se usar usuário e senha:

```powershell
sqlcmd -S localhost -U sa -P "SuaSenha" -i sql/00_create_database.sql
```

## Banco criado

```sql
AtlasComercialDW
```

## Consultas de teste

```sql
USE AtlasComercialDW;
GO

SELECT * FROM dw.vw_faturamento_mensal;
SELECT * FROM dw.vw_ranking_clientes;
SELECT * FROM dw.vw_mix_produtos;

EXEC dw.sp_resumo_cliente;
```

## O que o projeto demonstra

- Criação e manutenção de scripts T-SQL.
- Separação entre staging, data warehouse e auditoria.
- Carga com `MERGE`.
- Views para relatórios de negócio.
- Stored procedures para consultas reutilizáveis.
- Checks de qualidade para validar a base.
