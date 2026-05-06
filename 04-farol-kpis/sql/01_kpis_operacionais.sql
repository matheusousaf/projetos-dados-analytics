USE AtlasComercialDW;
GO

-- KPI 1: faturamento mensal.
SELECT
    mes_pedido,
    pedidos,
    faturamento_liquido,
    valor_cancelado,
    desconto_concedido
FROM dw.vw_faturamento_mensal
ORDER BY mes_pedido;
GO

-- KPI 2: top clientes por faturamento.
SELECT TOP (10)
    cliente_id_origem,
    cliente_nome,
    cidade,
    uf,
    pedidos,
    faturamento_liquido
FROM dw.vw_ranking_clientes
ORDER BY faturamento_liquido DESC;
GO

-- KPI 3: mix de produtos.
SELECT
    categoria,
    produto_nome,
    quantidade,
    faturamento_liquido
FROM dw.vw_mix_produtos
ORDER BY faturamento_liquido DESC;
GO

-- KPI 4: taxa de cancelamento por mes.
SELECT
    mes_pedido,
    COUNT(DISTINCT pedido_id) AS pedidos_total,
    COUNT(DISTINCT CASE WHEN status = 'CANCELADO' THEN pedido_id END) AS pedidos_cancelados,
    CAST(
        COUNT(DISTINCT CASE WHEN status = 'CANCELADO' THEN pedido_id END) * 100.0
        / NULLIF(COUNT(DISTINCT pedido_id), 0)
        AS DECIMAL(6, 2)
    ) AS taxa_cancelamento_percentual
FROM dw.FatoPedidoItem
GROUP BY mes_pedido
ORDER BY mes_pedido;
GO

-- KPI 5: qualidade das ultimas cargas.
SELECT TOP (20)
    carga_id,
    nome_processo,
    origem,
    registros_lidos,
    registros_rejeitados,
    percentual_rejeicao,
    status,
    started_at,
    finished_at
FROM audit.vw_qualidade_carga
ORDER BY carga_id DESC;
GO

