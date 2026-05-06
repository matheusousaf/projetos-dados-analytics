USE AtlasComercialDW;
GO

DELETE FROM stg.PedidoItemRaw;
GO

INSERT INTO stg.PedidoItemRaw (
    pedido_id,
    item_seq,
    data_pedido,
    cliente_id,
    cliente_nome,
    cidade,
    uf,
    produto_id,
    produto_nome,
    categoria,
    quantidade,
    preco_unitario,
    desconto_percentual,
    status,
    origem_sistema
)
VALUES
    (1001, 1, '2026-01-05', 10, 'Mercado Beira Mar', 'Fortaleza', 'CE', 501, 'Licenca ERP Protheus', 'Software', 2, 950.00, 5.00, 'FATURADO', 'ERP_SIMULADO'),
    (1001, 2, '2026-01-05', 10, 'Mercado Beira Mar', 'Fortaleza', 'CE', 610, 'Servico Implantacao', 'Servicos', 12, 180.00, 0.00, 'FATURADO', 'ERP_SIMULADO'),
    (1002, 1, '2026-01-12', 11, 'Clinica Sol Nascente', 'Caucaia', 'CE', 502, 'Modulo Financeiro', 'Software', 1, 720.00, 0.00, 'FATURADO', 'ERP_SIMULADO'),
    (1003, 1, '2026-02-02', 12, 'Distribuidora Cariri', 'Juazeiro do Norte', 'CE', 610, 'Servico Implantacao', 'Servicos', 8, 180.00, 10.00, 'FATURADO', 'ERP_SIMULADO'),
    (1004, 1, '2026-02-18', 13, 'Rede Varejo Dunas', 'Natal', 'RN', 503, 'Conector BI', 'Dados', 3, 390.00, 0.00, 'ABERTO', 'ERP_SIMULADO'),
    (1005, 1, '2026-03-03', 14, 'Industria Horizonte', 'Maracanau', 'CE', 504, 'Pacote Suporte Premium', 'Servicos', 6, 240.00, 0.00, 'FATURADO', 'ERP_SIMULADO'),
    (1006, 1, '2026-03-08', 10, 'Mercado Beira Mar', 'Fortaleza', 'CE', 503, 'Conector BI', 'Dados', 2, 390.00, 15.00, 'CANCELADO', 'ERP_SIMULADO');
GO

SELECT COUNT(*) AS registros_staging FROM stg.PedidoItemRaw;
GO

