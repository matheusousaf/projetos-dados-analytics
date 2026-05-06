USE AtlasComercialDW;
GO

SELECT 'staging_sem_registros' AS check_name, CASE WHEN COUNT(*) = 0 THEN 1 ELSE 0 END AS issue_count
FROM stg.PedidoItemRaw
UNION ALL
SELECT 'pedido_item_duplicado', COUNT(*) AS issue_count
FROM (
    SELECT pedido_id, item_seq
    FROM stg.PedidoItemRaw
    GROUP BY pedido_id, item_seq
    HAVING COUNT(*) > 1
) AS duplicados
UNION ALL
SELECT 'quantidade_invalida', COUNT(*) AS issue_count
FROM stg.PedidoItemRaw
WHERE quantidade <= 0
UNION ALL
SELECT 'preco_invalido', COUNT(*) AS issue_count
FROM stg.PedidoItemRaw
WHERE preco_unitario < 0
UNION ALL
SELECT 'status_desconhecido', COUNT(*) AS issue_count
FROM stg.PedidoItemRaw
WHERE status NOT IN ('ABERTO', 'FATURADO', 'CANCELADO')
UNION ALL
SELECT 'fato_sem_dimensao_cliente', COUNT(*) AS issue_count
FROM dw.FatoPedidoItem AS fato
LEFT JOIN dw.DimCliente AS cliente
    ON cliente.cliente_key = fato.cliente_key
WHERE cliente.cliente_key IS NULL
UNION ALL
SELECT 'fato_sem_dimensao_produto', COUNT(*) AS issue_count
FROM dw.FatoPedidoItem AS fato
LEFT JOIN dw.DimProduto AS produto
    ON produto.produto_key = fato.produto_key
WHERE produto.produto_key IS NULL;
GO

