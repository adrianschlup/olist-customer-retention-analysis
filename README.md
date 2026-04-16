# Olist E-commerce Analysis
### Análise de Retenção e Comportamento de Clientes em Marketplace Brasileiro

---

## Contexto

Este projeto analisa dados reais do marketplace brasileiro **Olist**, cobrindo o período de 2016 a 2018, com aproximadamente 100 mil pedidos. A análise foi conduzida sob a perspectiva de um **consultor externo** contratado para avaliar a saúde do negócio — com foco no comportamento do cliente, retenção e qualidade da experiência de compra.

O dataset foi disponibilizado publicamente pela Olist no Kaggle e é composto por 9 tabelas relacionadas, cobrindo pedidos, clientes, vendedores, produtos, pagamentos, avaliações e geolocalização.

---

## Problema Central

> *O marketplace crescia consistentemente em volume de novos pedidos — mas esse crescimento estava mascarando um problema estrutural de retenção.*

Mais de **65% dos pedidos foram entregues com prazo superior a 7 dias**. Em São Paulo, o maior mercado (42% do volume total), a média foi de 8,3 dias. Estudos recentes de mercado indicam que os consumidores esperam prazos cada vez menores, e que a experiência logística é um dos principais fatores de recompra. Os dados da Olist confirmam essa correlação de forma clara.

---

## Stack Utilizada

| Ferramenta | Uso |
|---|---|
| PostgreSQL 18 | Banco de dados relacional |
| DBeaver | Client SQL e execução de queries |
| Python (Jupyter / Pandas) | Tratamento de dados corrompidos no CSV |

---

## Estrutura do Repositório

```
olist-ecommerce-analysis/
├── queries/
│   ├── 01_ddl.sql               ← Criação das tabelas e estrutura do banco
│   ├── 02_exploracao.sql        ← Análise exploratória (EDA)
│   ├── 03_retencao.sql          ← Retenção, cohort e perfil de clientes
│   └── 04_entregas.sql          ← Análise de prazo e qualidade de entrega
└── README.md
```

---

## Qualidade dos Dados

Antes de iniciar a análise, foi identificado um problema na importação da tabela `order_reviews`: o arquivo CSV continha campos de texto livre com quebras de linha internas, o que corrompeu aproximadamente 29.000 registros durante a carga via DBeaver.

A solução foi utilizar a biblioteca **Pandas** em Python, que interpreta corretamente aspas com quebras de linha, reimportando os 99.224 registros íntegros via SQLAlchemy. Esse processo está documentado no notebook de tratamento de dados.

---

## Principais Análises e Resultados

### 1. Crescimento do Marketplace

O volume de pedidos cresceu de forma consistente ao longo de 2017 e 2018, com um pico expressivo em **novembro de 2017**, correspondente à Black Friday.

| Ano | Total de Pedidos |
|-----|-----------------|
| 2016 | 329 |
| 2017 | 45.101 |
| 2018 | 54.011 |

---

### 2. Retenção de Clientes — O Problema Central

**96,88% dos clientes compraram apenas uma vez.** Menos de 3% da base retornou para uma segunda compra.

| Compras | Clientes | % da Base |
|---------|----------|-----------|
| 1 | 93.099 | 96,88% |
| 2 | 2.745 | 2,86% |
| 3+ | 251 | 0,26% |

Entre os clientes que voltaram, a média foi de **2,11 compras** com intervalo médio de **88 dias** entre pedidos — indicando baixo engajamento mesmo entre os recorrentes.

---

### 3. Cohort de Retenção

A análise de cohort por mês da primeira compra confirma que a baixa retenção é um padrão **estrutural e consistente**, independente do período.

Nos cohorts de 2017, com tempo suficiente para retorno, a taxa oscilou entre **1,88% e 4,18%**. O cohort de novembro de 2017 — o maior, impulsionado pela Black Friday — registrou a **menor taxa de retorno: 1,88%**, sugerindo que clientes adquiridos via promoção retornam menos do que a média já baixa.

---

### 4. Prazo de Entrega — Distribuição Real

| Faixa de Entrega | Pedidos | % do Total | Média (dias) |
|-----------------|---------|------------|--------------|
| 0 a 7 dias | 33.696 | 34,93% | 4,8 |
| 8 a 14 dias | 36.397 | 37,73% | 10,6 |
| 15 a 30 dias | 22.260 | 23,07% | 19,9 |
| Acima de 30 dias | 4.117 | 4,27% | 42,4 |

Apenas **34,93% dos pedidos chegaram em até 7 dias**. A maioria dos clientes esperou mais de 10 dias para receber seus produtos.

---

### 5. Impacto do Atraso nas Avaliações

A correlação entre atraso e insatisfação é direta e severa:

| Situação | Pedidos | Média de Avaliação | % Avaliações Negativas |
|----------|---------|-------------------|----------------------|
| Entregue no prazo | 88.653 | 4,29 | 9,23% |
| Atraso até 7 dias | 4.428 | 3,18 | 36,07% |
| Atraso 8 a 14 dias | 1.758 | 1,75 | 77,99% |
| Atraso acima de 14 dias | 1.514 | 1,71 | 78,73% |

Um atraso superior a 7 dias resulta em queda de avaliação de 4,29 para menos de 2,0 — e eleva a taxa de avaliações negativas de 9% para quase 80%.

---

### 6. Distribuição Geográfica

O marketplace é fortemente concentrado no Sudeste, com SP respondendo por 42% dos pedidos. O padrão é claro: **quanto maior a distância do centro logístico, maior o prazo e menor a satisfação**.

| Estado | Pedidos | Prazo Médio | % Atraso | Avaliação Média |
|--------|---------|------------|----------|----------------|
| SP | 40.266 | 8,3 dias | 5,68% | 4,18 |
| RJ | 12.211 | 14,6 dias | 12,81% | 3,87 |
| MG | 11.285 | 11,5 dias | 5,35% | 4,12 |
| BA | 3.229 | 18,7 dias | 13,44% | 3,86 |
| CE | 1.273 | 20,5 dias | 15,24% | 3,87 |
| AL | 394 | 23,9 dias | 23,60% | 3,82 |

**Exceção relevante:** estados do Norte como AM e RO apresentam prazos longos, mas taxas de atraso e avaliações próximas à média nacional — sugerindo que a gestão correta da expectativa de prazo atenua a insatisfação, independentemente da velocidade.

---

### 7. Ticket Médio — Recorrentes vs Compra Única

| Perfil | Clientes | Ticket Médio Total | Ticket Médio por Pedido |
|--------|----------|-------------------|------------------------|
| Compra única | 90.557 | R$ 160,73 | R$ 160,73 |
| Recorrente | 2.801 | R$ 308,53 | R$ 145,85 |

Clientes recorrentes gastaram **menos por pedido** do que clientes de compra única — contrariando a hipótese de que a recompra estaria associada a maior engajamento ou valor percebido.

---

## Respaldo de Mercado

Os achados deste projeto estão alinhados com a literatura de mercado sobre logística e retenção em e-commerce:

- Segundo a **McKinsey**, 70% dos clientes consideram a entrega o fator mais importante na escolha de um varejista online — e 25% deixam de comprar após uma única entrega atrasada.
- Um estudo da **MetaPack** revelou que 96% dos clientes tendem a recomprar com base exclusivamente na experiência de entrega, e que entregas lentas levam 90% a migrar para concorrentes.
- O **NPS** de varejistas com entrega em 2 dias é 42, contra 28 para entregas acima de 5 dias — diferença de 50% no índice de recomendação.

A Olist operava em 2016–2018 com prazos médios entre 10 e 26 dias dependendo da região — substancialmente acima do que o mercado atual considera aceitável.

---

## Conclusão

O crescimento da Olist no período analisado foi real, mas frágil. O marketplace expandia sua base de novos clientes continuamente — porém não conseguia convertê-los em clientes fiéis.

A análise aponta que o **prazo de entrega** é o principal vetor de insatisfação e não-retorno: pedidos com atraso acima de 7 dias resultam em avaliações próximas ao mínimo e taxa de negatividade de quase 80%. Com apenas 35% dos pedidos chegando em até 7 dias, a maioria dos clientes vivia uma experiência abaixo do ideal — mesmo quando o prazo prometido era cumprido.

A recomendação central para um marketplace nesse estágio seria dupla: **reduzir o prazo real de entrega via expansão logística regional** e **calibrar os prazos estimados por região**, gerenciando a expectativa do cliente onde a velocidade ainda não é viável.

---

## Fonte dos Dados

- [Olist Brazilian E-Commerce Dataset — Kaggle](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce)
- McKinsey & Company — Delivery and customer retention research
- MetaPack — Delivery Matters: How Delivery affects Customer loyalty in E-commerce
- WorldMetrics — Ecommerce Delivery Statistics 2026
