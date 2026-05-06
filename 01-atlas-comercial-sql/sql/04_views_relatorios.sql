USE AtlasComercialDW;
GO

CREATE OR ALTER VIEW dw.vw_faturamento_mensal AS
SELECT
    fato.mes_pedido,
    COUNT(DISTINCT fato.pedido_id) AS pedidos,
    SUM(CASE WHEN fato.status = 'FATURADO' THEN fato.valor_liquido ELSE 0 END) AS faturamento_liquido,
    SUM(CASE WHEN fato.status = 'CANCELADO' THEN fato.valor_liquido ELSE 0 END) AS valor_cancelado,
    SUM(fato.valor_desconto) AS desconto_concedido
FROM dw.FatoPedidoItem AS fato
GROUP BY fato.mes_pedido;
GO

CREATE OR ALTER VIEW dw.vw_ranking_clientes AS
SELECT
    cliente.cliente_id_origem,
    cliente.cliente_nome,
    cliente.cidade,
    cliente.uf,
    COUNT(DISTINCT fato.pedido_id) AS pedidos,
    SUM(CASE WHEN fato.status = 'FATURADO' THEN fato.valor_liquido ELSE 0 END) AS faturamento_liquido
FROM dw.FatoPedidoItem AS fato
INNER JOIN dw.DimCliente AS cliente
    ON cliente.cliente_key = fato.cliente_key
GROUP BY
    cliente.cliente_id_origem,
    cliente.cliente_nome,
    cliente.cidade,
    cliente.uf;
GO

CREATE OR ALTER VIEW dw.vw_mix_produtos AS
SELECT
    produto.categoria,
    produto.produto_nome,
    SUM(fato.quantidade) AS quantidade,
    SUM(CASE WHEN fato.status = 'FATURADO' THEN fato.valor_liquido ELSE 0 END) AS faturamento_liquido
FROM dw.FatoPedidoItem AS fato
INNER JOIN dw.DimProduto AS produto
    ON produto.produto_key = fato.produto_key
GROUP BY
    produto.categoria,
    produto.produto_nome;
GO

CREATE OR ALTER VIEW audit.vw_qualidade_carga AS
SELECT
    carga_id,
    nome_processo,
    origem,
    registros_lidos,
    registros_rejeitados,
    CAST(registros_rejeitados * 100.0 / NULLIF(registros_lidos, 0) AS DECIMAL(6, 2)) AS percentual_rejeicao,
    status,
    started_at,
    finished_at
FROM audit.Carga;
GO

