# Medidas DAX sugeridas

```DAX
Faturamento Liquido =
CALCULATE(
    SUM(vw_powerbi_fato_pedidos[valor_liquido]),
    vw_powerbi_fato_pedidos[status] = "FATURADO"
)

Valor Cancelado =
CALCULATE(
    SUM(vw_powerbi_fato_pedidos[valor_liquido]),
    vw_powerbi_fato_pedidos[status] = "CANCELADO"
)

Pedidos =
DISTINCTCOUNT(vw_powerbi_fato_pedidos[pedido_id])

Pedidos Cancelados =
CALCULATE(
    DISTINCTCOUNT(vw_powerbi_fato_pedidos[pedido_id]),
    vw_powerbi_fato_pedidos[status] = "CANCELADO"
)

Taxa Cancelamento % =
DIVIDE([Pedidos Cancelados], [Pedidos])

Ticket Medio =
DIVIDE([Faturamento Liquido], [Pedidos])
```

