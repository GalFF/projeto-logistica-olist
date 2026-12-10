-- ANÁLISE 2: Onde está o gargalo?
-- PERGUNTA: o que pesa mais no prazo, a postagem pelo vendedor ou o transporte?
-- PERÍODO: jan/2017 a ago/2018, pedidos entregues (96.203). Estados com 100+ pedidos.
-- CONCLUSÃO:
-- O transporte (9,3 dias) responde por cerca de 74% do prazo total de 12,5 dias;
-- a postagem leva 3,2 dias (cerca de 26%). Só 1 pedido não tem data de postagem.
-- A postagem é parecida entre estados (2,8 a 3,5 dias); a diferença de prazo vem do transporte,
-- que vai de 5,6 dias (SP) a 23,4 dias (AM).
-- 8 dos 10 estados com transporte mais longo têm atraso acima da média (8,1%);
-- as exceções são AM e RO, que têm poucos pedidos.
-- RS e RJ têm o mesmo transporte (12,0 dias), mas atrasos de 7,2% e 13,5%;
-- SP é o mais rápido, mas atrasa um pouco mais que MG e PR.
-- Isso indica que o atraso não depende só da velocidade (ver 03_prazo_prometido_por_estado.sql).

-- 2A. Média geral por etapa
SELECT
  COUNT(*) AS pedidos,
  COUNT(dias_ate_postagem) AS com_data_postagem,
  ROUND(AVG(dias_ate_postagem), 1) AS dias_ate_postagem,
  ROUND(AVG(dias_transporte), 1)   AS dias_transporte,
  ROUND(AVG(dias_entrega), 1)      AS dias_total
FROM olist.vw_entregas
WHERE data_compra BETWEEN '2017-01-01' AND '2018-08-31';

-- 2B. Etapas por estado
SELECT
  estado_cliente,
  COUNT(*) AS pedidos,
  ROUND(AVG(dias_ate_postagem), 1) AS dias_ate_postagem,
  ROUND(AVG(dias_transporte), 1)   AS dias_transporte,
  ROUND(AVG(dias_entrega), 1)      AS dias_total,
  ROUND(100 * COUNTIF(status_entrega = 'Atrasado') / COUNT(*), 1) AS pct_atraso
FROM olist.vw_entregas
WHERE data_compra BETWEEN '2017-01-01' AND '2018-08-31'
GROUP BY estado_cliente
HAVING COUNT(*) >= 100
ORDER BY dias_transporte DESC;
