# Runbook de restore multi-banco

## 1. Pre-check

- Confirmar origem do backup e data de geracao.
- Validar espaco em disco.
- Confirmar versao do banco de destino.
- Verificar se o ambiente e laboratorio, homologacao ou producao.
- Alinhar janela de execucao e impacto esperado.
- Garantir credenciais com permissao suficiente.

## 2. Execucao

- SQL Server: validar `RESTORE FILELISTONLY`, restaurar `.bak` e aplicar `WITH MOVE` se necessario.
- PostgreSQL: recriar database e usar `pg_restore` para formato custom ou `psql` para dump SQL.
- Oracle: usar Data Pump (`impdp`) com directory object e schema correto.
- Firebird: usar `gbak` com backup `.fbk` e destino `.fdb`.

## 3. Pos-check

- Conferir se a base abriu sem erro.
- Contar tabelas principais.
- Executar consulta simples de integridade.
- Comparar quantidade de registros esperada.
- Registrar tempo de restore, status e observacoes.

## 4. Rollback

- Manter backup anterior ate validacao final.
- Em caso de falha, preservar logs.
- Restaurar versao anterior ou recriar ambiente limpo.

## 5. Evidencias

Guarde prints, logs de comando, horario de inicio/fim e resultado das queries de validacao.

