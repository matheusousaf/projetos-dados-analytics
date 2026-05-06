USE AtlasComercialDW;
GO

IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = N'stg')
    EXEC(N'CREATE SCHEMA stg');
GO

IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = N'dw')
    EXEC(N'CREATE SCHEMA dw');
GO

IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = N'audit')
    EXEC(N'CREATE SCHEMA audit');
GO

DROP TABLE IF EXISTS dw.FatoPedidoItem;
DROP TABLE IF EXISTS dw.DimProduto;
DROP TABLE IF EXISTS dw.DimCliente;
DROP TABLE IF EXISTS audit.Carga;
DROP TABLE IF EXISTS stg.PedidoItemRaw;
GO

CREATE TABLE stg.PedidoItemRaw (
    pedido_id INT NOT NULL,
    item_seq INT NOT NULL,
    data_pedido DATE NOT NULL,
    cliente_id INT NOT NULL,
    cliente_nome VARCHAR(120) NOT NULL,
    cidade VARCHAR(80) NOT NULL,
    uf CHAR(2) NOT NULL,
    produto_id INT NOT NULL,
    produto_nome VARCHAR(120) NOT NULL,
    categoria VARCHAR(80) NOT NULL,
    quantidade DECIMAL(12, 2) NOT NULL,
    preco_unitario DECIMAL(12, 2) NOT NULL,
    desconto_percentual DECIMAL(5, 2) NOT NULL CONSTRAINT DF_PedidoItemRaw_Desconto DEFAULT 0,
    status VARCHAR(20) NOT NULL,
    origem_sistema VARCHAR(40) NOT NULL CONSTRAINT DF_PedidoItemRaw_Origem DEFAULT 'ERP_SIMULADO',
    loaded_at DATETIME2(0) NOT NULL CONSTRAINT DF_PedidoItemRaw_LoadedAt DEFAULT SYSDATETIME(),
    CONSTRAINT PK_PedidoItemRaw PRIMARY KEY (pedido_id, item_seq)
);
GO

CREATE TABLE dw.DimCliente (
    cliente_key INT IDENTITY(1, 1) NOT NULL CONSTRAINT PK_DimCliente PRIMARY KEY,
    cliente_id_origem INT NOT NULL CONSTRAINT UQ_DimCliente_Origem UNIQUE,
    cliente_nome VARCHAR(120) NOT NULL,
    cidade VARCHAR(80) NOT NULL,
    uf CHAR(2) NOT NULL,
    updated_at DATETIME2(0) NOT NULL CONSTRAINT DF_DimCliente_UpdatedAt DEFAULT SYSDATETIME()
);
GO

CREATE TABLE dw.DimProduto (
    produto_key INT IDENTITY(1, 1) NOT NULL CONSTRAINT PK_DimProduto PRIMARY KEY,
    produto_id_origem INT NOT NULL CONSTRAINT UQ_DimProduto_Origem UNIQUE,
    produto_nome VARCHAR(120) NOT NULL,
    categoria VARCHAR(80) NOT NULL,
    updated_at DATETIME2(0) NOT NULL CONSTRAINT DF_DimProduto_UpdatedAt DEFAULT SYSDATETIME()
);
GO

CREATE TABLE dw.FatoPedidoItem (
    pedido_item_id VARCHAR(40) NOT NULL CONSTRAINT PK_FatoPedidoItem PRIMARY KEY,
    pedido_id INT NOT NULL,
    item_seq INT NOT NULL,
    data_pedido DATE NOT NULL,
    mes_pedido CHAR(7) NOT NULL,
    cliente_key INT NOT NULL,
    produto_key INT NOT NULL,
    quantidade DECIMAL(12, 2) NOT NULL,
    preco_unitario DECIMAL(12, 2) NOT NULL,
    desconto_percentual DECIMAL(5, 2) NOT NULL,
    valor_bruto DECIMAL(14, 2) NOT NULL,
    valor_desconto DECIMAL(14, 2) NOT NULL,
    valor_liquido DECIMAL(14, 2) NOT NULL,
    status VARCHAR(20) NOT NULL,
    origem_sistema VARCHAR(40) NOT NULL,
    loaded_at DATETIME2(0) NOT NULL CONSTRAINT DF_FatoPedidoItem_LoadedAt DEFAULT SYSDATETIME(),
    CONSTRAINT FK_FatoPedidoItem_DimCliente FOREIGN KEY (cliente_key) REFERENCES dw.DimCliente(cliente_key),
    CONSTRAINT FK_FatoPedidoItem_DimProduto FOREIGN KEY (produto_key) REFERENCES dw.DimProduto(produto_key)
);
GO

CREATE TABLE audit.Carga (
    carga_id INT IDENTITY(1, 1) NOT NULL CONSTRAINT PK_Carga PRIMARY KEY,
    nome_processo VARCHAR(120) NOT NULL,
    origem VARCHAR(80) NOT NULL,
    registros_lidos INT NOT NULL,
    registros_rejeitados INT NOT NULL,
    status VARCHAR(20) NOT NULL,
    mensagem VARCHAR(500) NULL,
    started_at DATETIME2(0) NOT NULL CONSTRAINT DF_Carga_StartedAt DEFAULT SYSDATETIME(),
    finished_at DATETIME2(0) NULL
);
GO

