USE AtlasComercialDW;
GO

CREATE OR ALTER VIEW dw.vw_powerbi_fato_pedidos AS
SELECT
    fato.pedido_item_id,
    fato.pedido_id,
    fato.item_seq,
    fato.data_pedido,
    fato.mes_pedido,
    cliente.cliente_id_origem AS cliente_id,
    cliente.cliente_nome,
    cliente.cidade,
    cliente.uf,
    produto.produto_id_origem AS produto_id,
    produto.produto_nome,
    produto.categoria,
    fato.quantidade,
    fato.preco_unitario,
    fato.desconto_percentual,
    fato.valor_bruto,
    fato.valor_desconto,
    fato.valor_liquido,
    fato.status,
    fato.origem_sistema
FROM dw.FatoPedidoItem AS fato
INNER JOIN dw.DimCliente AS cliente
    ON cliente.cliente_key = fato.cliente_key
INNER JOIN dw.DimProduto AS produto
    ON produto.produto_key = fato.produto_key;
GO

CREATE OR ALTER VIEW dw.vw_powerbi_calendario AS
SELECT DISTINCT
    data_pedido,
    YEAR(data_pedido) AS ano,
    MONTH(data_pedido) AS mes_numero,
    mes_pedido AS ano_mes
FROM dw.FatoPedidoItem;
GO

