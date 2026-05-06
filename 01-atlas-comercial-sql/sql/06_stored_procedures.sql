USE AtlasComercialDW;
GO

CREATE OR ALTER PROCEDURE audit.sp_registrar_carga
    @nome_processo VARCHAR(120),
    @origem VARCHAR(80),
    @registros_lidos INT,
    @registros_rejeitados INT,
    @status VARCHAR(20),
    @mensagem VARCHAR(500) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO audit.Carga (
        nome_processo,
        origem,
        registros_lidos,
        registros_rejeitados,
        status,
        mensagem,
        finished_at
    )
    VALUES (
        @nome_processo,
        @origem,
        @registros_lidos,
        @registros_rejeitados,
        @status,
        @mensagem,
        SYSDATETIME()
    );
END;
GO

CREATE OR ALTER PROCEDURE dw.sp_resumo_cliente
    @cliente_id_origem INT = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        cliente.cliente_id_origem,
        cliente.cliente_nome,
        COUNT(DISTINCT fato.pedido_id) AS pedidos,
        SUM(CASE WHEN fato.status = 'FATURADO' THEN fato.valor_liquido ELSE 0 END) AS faturamento_liquido,
        MAX(fato.data_pedido) AS ultima_compra
    FROM dw.FatoPedidoItem AS fato
    INNER JOIN dw.DimCliente AS cliente
        ON cliente.cliente_key = fato.cliente_key
    WHERE @cliente_id_origem IS NULL
        OR cliente.cliente_id_origem = @cliente_id_origem
    GROUP BY
        cliente.cliente_id_origem,
        cliente.cliente_nome
    ORDER BY faturamento_liquido DESC;
END;
GO

