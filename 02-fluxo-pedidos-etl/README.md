# Fluxo Pedidos ETL

Pipeline ETL em Python para processar pedidos comerciais. O projeto lê um CSV bruto, valida regras de qualidade, transforma campos, carrega um banco SQLite analítico e exporta CSVs prontos para análise.

## Como rodar

```powershell
$env:PYTHONPATH = "src"
python -m fluxo_etl.run_pipeline --input data/raw/pedidos_erp.csv --db data/processed/pedidos_analytics.sqlite --export-dir data/processed
python -m unittest discover tests
```

## Saídas geradas

- `data/processed/pedidos_analytics.sqlite`
- `data/processed/fato_pedidos.csv`
- `data/processed/resumo_mensal.csv`
- `data/processed/ranking_clientes.csv`
- `data/processed/qualidade_carga.csv`

## Regras de qualidade

- Colunas obrigatórias precisam existir.
- `pedido_id` + `item_seq` não pode duplicar.
- Quantidade precisa ser maior que zero.
- Preço e desconto precisam ser válidos.
- Status permitido: `ABERTO`, `FATURADO`, `CANCELADO`.
- Datas precisam estar no formato `YYYY-MM-DD`.

## Blueprint Apache Hop

A pasta `hop-blueprint` descreve como o fluxo poderia ser modelado no Apache Hop, usando etapas equivalentes como input CSV, seleção de campos, validação, cálculo, lookup em banco, saída em tabela e registro de erros.
