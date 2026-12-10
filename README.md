# Painel de Desempenho Logístico: e-commerce brasileiro (Olist)

Análise de prazos, atrasos e satisfação nas entregas de um e-commerce brasileiro, feita com **SQL (BigQuery)** e um dashboard no **Looker Studio**.

🔗 **Dashboard:** [Abrir no Looker Studio](https://datastudio.google.com/reporting/3f468b60-ea3c-4071-90d4-f9581363ce23/page/7MDFG)

![Visão geral do dashboard](imagem/dashboard_visao_geral.PNG)

## Objetivo

Medir o desempenho das entregas, identificar onde o prazo se perde e entender o impacto do atraso na satisfação do cliente.

Perguntas de negócio:

1. Onde mais se atrasa?
2. O que pesa mais no prazo: a postagem ou o transporte?
3. Por que o atraso varia tanto entre estados?
4. O atraso derruba a nota de avaliação?
5. Quais vendedores demoram mais para postar?

## Dados

- **Fonte:** [Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) (Kaggle)
- **Licença do dataset:** CC BY-NC-SA 4.0 (os arquivos não são redistribuídos neste repositório)
- **Recorte:** pedidos com status `delivered`, comprados de **jan/2017 a ago/2018** (96.203 pedidos). O fim de 2016 e o fim de 2018 têm poucos pedidos e distorceriam as médias.

## Ferramentas

Google BigQuery (SQL), Google Cloud Shell (carga dos dados) e Looker Studio (dashboard).

## Modelagem

A view `olist.vw_entregas` tem **uma linha por pedido entregue**, com prazos, frete, nota e status de entrega. Os itens são agregados antes do join com `orders`, porque um pedido pode ter vários itens em `order_items` e um join direto duplicaria o frete e o valor.

O dashboard se conecta apenas a essa view.

## Principais resultados

Período: jan/2017 a ago/2018, 96.203 pedidos entregues.

| Indicador | Valor |
|---|---|
| Pedidos entregues com atraso | 8,1% (7.822 pedidos) |
| Prazo médio de entrega | 12,5 dias |
| Tempo até a postagem | 3,2 dias |
| Tempo de transporte | 9,3 dias |
| Nota média | 4,16 |

### 1. O atraso se concentra no Nordeste

Os 9 estados do Nordeste ficam acima da média nacional de 8,1%, liderados por **AL (24,0%), MA (19,6%) e PI (16,0%)**. O AL atrasa cerca de 3 vezes a média. O RJ (13,5%) é a exceção do Sudeste, enquanto SP (5,9%) e MG (5,6%) ficam abaixo da média. SP e RJ somam cerca de 52% dos pedidos atrasados do país por causa do volume.

### 2. O gargalo é o transporte

O transporte responde por cerca de **74% do prazo total** (9,3 de 12,5 dias), e a postagem por cerca de 26% (3,2 dias). A postagem é parecida entre estados (2,8 a 3,5 dias), então a diferença de prazo vem do transporte, que vai de 5,6 dias em SP a 23,4 dias no AM.

### 3. O prazo prometido explica boa parte do atraso entre estados

- Dos 9 estados com menor folga entre prazo prometido e entregue (até 11,2 dias), 7 atrasam mais de 12%. As exceções são SP (5,9%) e MS (11,6%).
- AL e MA têm as menores folgas (8,6 e 9,4 dias) e os maiores atrasos.
- AM e RO têm transporte longo (23,4 e 16,5 dias), mas prometem cerca de 20 dias de folga e quase não atrasam.
- RJ e RS entregam no mesmo tempo (15,2 dias), mas o RJ promete 26,9 dias e o RS 29,1. O RJ atrasa 13,5%, contra 7,2% do RS.

A folga média não explica tudo: MG e PR têm a mesma folga de PB e PE (13,2 dias) e atrasam cerca de metade.

### 4. O atraso está associado a notas muito menores

| Situação da entrega | Pedidos | Nota média | Notas baixas (2 ou menos) |
|---|---|---|---|
| No prazo | 88.381 | 4,30 | 9,2% |
| Atraso de até 3 dias | 3.160 | 3,60 | 24,0% |
| Atraso de 4 a 7 dias | 1.802 | 2,11 | 67,6% |
| Atraso de mais de 7 dias | 2.860 | 1,70 | 79,2% |

A nota cai 2,6 pontos entre quem recebe no prazo e quem recebe com mais de 7 dias de atraso. A maior queda ocorre entre "até 3 dias" e "4 a 7 dias" (1,49 ponto). Os atrasos são 8,1% dos pedidos, mas respondem por cerca de um terço das notas baixas (estimativa).

### 5. A postagem lenta está concentrada em poucos vendedores

Entre os 621 vendedores com 30 ou mais pedidos (cerca de 83% dos pedidos), a mediana de postagem é de cerca de 2,5 dias. Os 10 mais lentos levam de 10,8 a 18,2 dias. Nove deles têm atraso acima da média e nove têm nota abaixo da média. Juntos somam cerca de 1,7% dos pedidos.

## Possíveis ações (hipóteses a avaliar)

- Rever o prazo prometido para os estados de menor folga (AL, MA e outros do Nordeste) e para o RJ.
- Acompanhar de perto os vendedores com postagem muito acima da mediana.
- Priorizar a prevenção de atrasos acima de 3 dias, faixa em que a nota mais cai.

Estas são ideias derivadas dos dados, e o dataset não permite medir o efeito de cada uma.

## KPIs do dashboard

Pedidos entregues, receita de produtos, ticket médio, nota média, % de entregas no prazo, prazo médio, atraso médio e frete médio. Filtros por período, estado do cliente e estado do vendedor.

## Limitações

- O dataset **não tem transportadora**: a análise é por estado e por vendedor.
- Em pedidos com itens de mais de um vendedor, a view usa `MIN(seller_id)`.
- O tempo "até a postagem" começa na compra, então inclui a aprovação do pagamento e não é só tempo do vendedor.
- Estados com menos de 100 pedidos (AC, AP e RR) ficaram fora das comparações. AM e RO têm menos de 250 pedidos, e seus percentuais oscilam bastante.
- Dos 10 vendedores mais lentos, 8 têm menos de 100 pedidos. O resultado é um sinal de alerta, não um ranking definitivo.
- As relações com a nota são **associações**, não causas comprovadas.
- Os dados são históricos (2016 a 2018) e não refletem a operação atual.

## Estrutura do repositório

```
projeto-logistica-olist/
├── sql/
│   ├── 00_criar_view_vw_entregas.sql
│   ├── 01_atraso_por_estado.sql
│   ├── 02_gargalo_tempo_por_etapa.sql
│   ├── 03_prazo_prometido_por_estado.sql
│   ├── 04_nota_por_faixa_de_atraso.sql
│   └── 05_vendedores_lentos_postagem.sql
├── imagens/
│   └── dashboard_visao_geral.png
└── README.md
```

## Como reproduzir

1. Baixe o dataset no [Kaggle](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce).
2. No BigQuery, crie o dataset `olist` (região `southamerica-east1`) e carregue os 9 CSVs como tabelas: `orders`, `order_items`, `customers`, `sellers`, `order_reviews`, `products`, `geolocation`, `order_payments` e `category_translation`. Uma opção é usar o Cloud Shell com o comando `bq load --autodetect --skip_leading_rows=1` para cada arquivo (na tabela `order_reviews`, adicione `--allow_quoted_newlines`).
3. Execute `sql/00_criar_view_vw_entregas.sql`.
4. Execute as análises `01` a `05`.
5. No Looker Studio, conecte a view `olist.vw_entregas` e crie os campos calculados dos KPIs.

> No modo sandbox do BigQuery, tabelas e views expiram após 60 dias. Os arquivos deste repositório permitem recriar tudo.

## Autor

[Gabriel Alves] · [LinkedIn](https://www.linkedin.com/in/gabriel-alves-86846514b/)
