# Modelagem

## Staging

`stg.PedidoItemRaw` recebe linhas de pedido no formato mais proximo possivel da origem. Essa camada preserva dados operacionais e facilita reprocessamento.

## Dimensoes

- `dw.DimCliente`: cadastro simplificado de clientes.
- `dw.DimProduto`: cadastro simplificado de produtos.

## Fato

`dw.FatoPedidoItem` guarda cada item de pedido com medidas de quantidade, valor bruto, desconto e valor liquido.

## Auditoria

`audit.Carga` registra execucoes de cargas, quantidade de registros e status.

