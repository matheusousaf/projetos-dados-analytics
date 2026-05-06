# Sentinela Restore DB

Playbook e scripts para orientar restauração de bases em SQL Server, PostgreSQL, Oracle Data Pump e Firebird.

## Objetivo

Padronizar uma rotina operacional de restore: preparação, execução, validação e registro do procedimento.

## Aviso

Os scripts foram feitos para estudo e laboratório. Antes de executar em ambiente real, revise nomes de servidores, usuários, caminhos, permissões, estratégia de backup e política de segurança.

## Scripts

| Arquivo | Banco | Uso |
| --- | --- | --- |
| `scripts/restore-sqlserver.ps1` | SQL Server | Restaura `.bak` usando `sqlcmd`. |
| `scripts/restore-postgresql.ps1` | PostgreSQL | Restaura `.backup`, `.dump` ou `.sql`. |
| `scripts/restore-oracle-datapump.ps1` | Oracle | Importa dump via `impdp`. |
| `scripts/restore-firebird.ps1` | Firebird | Restaura `.fbk` via `gbak`. |

## Como explicar o projeto

O foco é mostrar organização operacional: checar pré-requisitos, executar a restauração, validar a base e documentar o resultado.
