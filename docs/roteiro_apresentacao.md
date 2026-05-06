# Roteiro de apresentação dos projetos

## Resumo de 60 segundos

Esta coleção reúne quatro projetos independentes de dados: uma base analítica em SQL Server, um ETL em Python, um conjunto de scripts de restore multi-banco e uma especificação de KPIs para relatórios. A proposta é mostrar um fluxo completo: receber dados brutos, validar, organizar, consultar, documentar e disponibilizar informação para análise.

## Pontos para demonstrar

1. Comece pelo `README.md` da raiz e mostre a lista dos projetos.
2. Rode o ETL Python e mostre os arquivos gerados em `data/processed`.
3. Abra os scripts do `Atlas Comercial SQL` e explique staging, dimensões, fato e views.
4. Mostre o `Sentinela Restore DB` como exemplo de documentação operacional.
5. Termine com o `Farol KPIs`, mostrando consultas e especificação de dashboard.

## Como responder "por que esses projetos?"

Porque eles representam rotinas comuns em ambientes de dados: carga, validação, modelagem, consulta, restauração e documentação. Cada projeto é pequeno o suficiente para ser estudado, mas completo o bastante para demonstrar uma prática real.
