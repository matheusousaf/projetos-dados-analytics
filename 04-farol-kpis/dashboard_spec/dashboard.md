# Especificacao de dashboard

## Pagina 1 - Visao executiva

Cards:

- Faturamento liquido.
- Pedidos faturados.
- Ticket medio.
- Taxa de cancelamento.

Graficos:

- Linha: faturamento liquido por mes.
- Barras: top 10 clientes.
- Barras: faturamento por categoria.
- Tabela: ultimas cargas com status.

Filtros:

- Periodo.
- UF.
- Status.
- Categoria.

## Pagina 2 - Qualidade de dados

Cards:

- Registros lidos.
- Registros rejeitados.
- Percentual de rejeicao.
- Ultima carga com sucesso.

Tabela:

- Carga, origem, registros lidos, rejeitados, status, inicio e fim.

## Regras visuais

- Cores de alerta apenas para erros e cancelamentos.
- Faturamento sempre em moeda.
- Percentuais com duas casas decimais.
- Datas no formato `dd/MM/yyyy`.

