# Blueprint Apache Hop - ETL pedidos

Este desenho descreve como o pipeline Python pode ser reproduzido no Apache Hop.

## Pipeline: `etl_pedidos_comerciais`

| Ordem | Step/Transform Hop sugerido | Objetivo |
| --- | --- | --- |
| 1 | CSV File Input | Ler `data/raw/pedidos_erp.csv`. |
| 2 | Select Values | Ajustar tipos de dados e renomear campos tecnicos. |
| 3 | Data Validator | Validar campos obrigatorios, status permitido, quantidade e desconto. |
| 4 | Calculator | Calcular `valor_bruto`, `valor_desconto`, `valor_liquido` e `mes_pedido`. |
| 5 | Unique Rows | Bloquear duplicidade por `pedido_id` + `item_seq`. |
| 6 | Database Lookup | Resolver chaves de cliente e produto, quando houver base de apoio. |
| 7 | Table Output | Carregar `dim_clientes`, `dim_produtos` e `fato_pedidos`. |
| 8 | Text File Output | Exportar datasets para BI. |
| 9 | Write to Log | Registrar contagens e status de carga. |

## Workflow: `wf_carga_pedidos`

1. Verificar se o arquivo existe.
2. Executar pipeline `etl_pedidos_comerciais`.
3. Se sucesso, mover/exportar arquivos processados.
4. Se erro, registrar log e interromper carga.

