USE AtlasComercialDW;
GO

BEGIN TRY
    BEGIN TRANSACTION;

    MERGE dw.DimCliente AS target
    USING (
        SELECT DISTINCT
            cliente_id,
            cliente_nome,
            cidade,
            uf
        FROM stg.PedidoItemRaw
    ) AS source
    ON target.cliente_id_origem = source.cliente_id
    WHEN MATCHED THEN
        UPDATE SET
            cliente_nome = source.cliente_nome,
            cidade = source.cidade,
            uf = source.uf,
            updated_at = SYSDATETIME()
    WHEN NOT MATCHED THEN
        INSERT (cliente_id_origem, cliente_nome, cidade, uf)
        VALUES (source.cliente_id, source.cliente_nome, source.cidade, source.uf);

    MERGE dw.DimProduto AS target
    USING (
        SELECT DISTINCT
            produto_id,
            produto_nome,
            categoria
        FROM stg.PedidoItemRaw
    ) AS source
    ON target.produto_id_origem = source.produto_id
    WHEN MATCHED THEN
        UPDATE SET
            produto_nome = source.produto_nome,
            categoria = source.categoria,
            updated_at = SYSDATETIME()
    WHEN NOT MATCHED THEN
        INSERT (produto_id_origem, produto_nome, categoria)
        VALUES (source.produto_id, source.produto_nome, source.categoria);

    MERGE dw.FatoPedidoItem AS target
    USING (
        SELECT
            CONCAT(raw.pedido_id, '-', raw.item_seq) AS pedido_item_id,
            raw.pedido_id,
            raw.item_seq,
            raw.data_pedido,
            CONVERT(CHAR(7), raw.data_pedido, 120) AS mes_pedido,
            cliente.cliente_key,
            produto.produto_key,
            raw.quantidade,
            raw.preco_unitario,
            raw.desconto_percentual,
            CAST(raw.quantidade * raw.preco_unitario AS DECIMAL(14, 2)) AS valor_bruto,
            CAST((raw.quantidade * raw.preco_unitario) * (raw.desconto_percentual / 100.0) AS DECIMAL(14, 2)) AS valor_desconto,
            CAST((raw.quantidade * raw.preco_unitario) * (1 - raw.desconto_percentual / 100.0) AS DECIMAL(14, 2)) AS valor_liquido,
            raw.status,
            raw.origem_sistema
        FROM stg.PedidoItemRaw AS raw
        INNER JOIN dw.DimCliente AS cliente
            ON cliente.cliente_id_origem = raw.cliente_id
        INNER JOIN dw.DimProduto AS produto
            ON produto.produto_id_origem = raw.produto_id
    ) AS source
    ON target.pedido_item_id = source.pedido_item_id
    WHEN MATCHED THEN
        UPDATE SET
            data_pedido = source.data_pedido,
            mes_pedido = source.mes_pedido,
            cliente_key = source.cliente_key,
            produto_key = source.produto_key,
            quantidade = source.quantidade,
            preco_unitario = source.preco_unitario,
            desconto_percentual = source.desconto_percentual,
            valor_bruto = source.valor_bruto,
            valor_desconto = source.valor_desconto,
            valor_liquido = source.valor_liquido,
            status = source.status,
            origem_sistema = source.origem_sistema,
            loaded_at = SYSDATETIME()
    WHEN NOT MATCHED THEN
        INSERT (
            pedido_item_id,
            pedido_id,
            item_seq,
            data_pedido,
            mes_pedido,
            cliente_key,
            produto_key,
            quantidade,
            preco_unitario,
            desconto_percentual,
            valor_bruto,
            valor_desconto,
            valor_liquido,
            status,
            origem_sistema
        )
        VALUES (
            source.pedido_item_id,
            source.pedido_id,
            source.item_seq,
            source.data_pedido,
            source.mes_pedido,
            source.cliente_key,
            source.produto_key,
            source.quantidade,
            source.preco_unitario,
            source.desconto_percentual,
            source.valor_bruto,
            source.valor_desconto,
            source.valor_liquido,
            source.status,
            source.origem_sistema
        );

    INSERT INTO audit.Carga (
        nome_processo,
        origem,
        registros_lidos,
        registros_rejeitados,
        status,
        mensagem,
        finished_at
    )
    SELECT
        'Carga DW PedidoItem',
        'stg.PedidoItemRaw',
        COUNT(*),
        0,
        'SUCESSO',
        'Carga executada com MERGE para dimensoes e fato.',
        SYSDATETIME()
    FROM stg.PedidoItemRaw;

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;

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
        'Carga DW PedidoItem',
        'stg.PedidoItemRaw',
        0,
        0,
        'ERRO',
        ERROR_MESSAGE(),
        SYSDATETIME()
    );

    THROW;
END CATCH;
GO

SELECT
    (SELECT COUNT(*) FROM dw.DimCliente) AS clientes,
    (SELECT COUNT(*) FROM dw.DimProduto) AS produtos,
    (SELECT COUNT(*) FROM dw.FatoPedidoItem) AS itens_pedido;
GO

