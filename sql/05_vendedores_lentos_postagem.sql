-- ANÁLISE 5: Quais vendedores demoram mais para postar?
-- PERGUNTA: entre vendedores com volume relevante, quem demora mais até postar?
-- PERÍODO: jan/2017 a ago/2018, vendedores com 30+ pedidos (621 vendedores, ~83% dos pedidos).
-- CONCLUSÃO:
-- Os 10 vendedores mais lentos levam de 10,8 a 18,2 dias para postar, contra mediana de
-- cerca de 2,5 dias (p90: cerca de 5,4 dias) entre os 621 vendedores.
-- 9 dos 10 têm atraso acima da média nacional (8,1%) e 9 dos 10 têm nota abaixo da média (4,16).
-- O problema é concentrado: os 10 somam ~1,7% dos pedidos (1.602).
-- Postagem lenta nem sempre vira atraso (ex.: 10,8 dias com 6,6% de atraso), o que sugere
-- que o prazo prometido pode embutir a demora (hipótese não verificada).
-- Cuidado: 8 dos 10 têm menos de 100 pedidos; e o prazo inclui a aprovação do pagamento.

-- 5A. Os 10 vendedores mais lentos
SELECT
  seller_id,
  estado_vendedor,
  COUNT(*) AS pedidos,
  ROUND(AVG(dias_ate_postagem), 1) AS dias_ate_postagem,
  ROUND(100 * COUNTIF(status_entrega = 'Atrasado') / COUNT(*), 1) AS pct_atraso,
  ROUND(AVG(nota), 2) AS nota_media
FROM olist.vw_entregas
WHERE data_compra BETWEEN '2017-01-01' AND '2018-08-31'
GROUP BY seller_id, estado_vendedor
HAVING COUNT(*) >= 30
ORDER BY dias_ate_postagem DESC
LIMIT 10;

-- 5B. Referência: mediana e p90 da postagem entre vendedores com 30+ pedidos
WITH v AS (
  SELECT seller_id, COUNT(*) AS pedidos, AVG(dias_ate_postagem) AS media_postagem
  FROM olist.vw_entregas
  WHERE data_compra BETWEEN '2017-01-01' AND '2018-08-31'
  GROUP BY seller_id
  HAVING COUNT(*) >= 30
)
SELECT
  COUNT(*)                                                    AS vendedores,
  SUM(pedidos)                                                AS pedidos_cobertos,
  ROUND(APPROX_QUANTILES(media_postagem, 100)[OFFSET(50)], 1) AS mediana_postagem,
  ROUND(APPROX_QUANTILES(media_postagem, 100)[OFFSET(90)], 1) AS p90_postagem
FROM v;
