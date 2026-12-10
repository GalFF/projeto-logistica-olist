-- ANÁLISE 1: Onde mais se atrasa?
-- PERGUNTA: quais estados de destino têm o maior % de atraso?
-- PERÍODO: jan/2017 a ago/2018, pedidos entregues. Estados com 100+ pedidos.
-- CONCLUSÃO:
-- Média geral: 8,1% de atraso (7.822 de 96.203 pedidos).
-- Os 9 estados do Nordeste ficam acima da média, liderados por AL (24,0%),
-- MA (19,6%) e PI (16,0%). O AL atrasa cerca de 3x a média nacional.
-- O RJ (13,5%) é a exceção do Sudeste; SP (5,9%) e MG (5,6%) ficam abaixo da média.
-- SP e RJ somam cerca de 52% dos pedidos atrasados do país, por causa do volume.
-- Cuidado: AM e RO têm menos de 250 pedidos, então o percentual oscila bastante.
-- AC, AP e RR ficaram de fora (menos de 100 pedidos).

-- 1A. Atraso por estado
SELECT
  estado_cliente,
  COUNT(*) AS pedidos,
  COUNTIF(status_entrega = 'Atrasado') AS atrasados,
  ROUND(100 * COUNTIF(status_entrega = 'Atrasado') / COUNT(*), 1) AS pct_atraso
FROM olist.vw_entregas
WHERE data_compra BETWEEN '2017-01-01' AND '2018-08-31'
GROUP BY estado_cliente
HAVING COUNT(*) >= 100
ORDER BY pct_atraso DESC;

-- 1B. Média geral (referência)
SELECT
  COUNT(*) AS pedidos,
  COUNTIF(status_entrega = 'Atrasado') AS atrasados,
  ROUND(100 * COUNTIF(status_entrega = 'Atrasado') / COUNT(*), 1) AS pct_atraso_geral
FROM olist.vw_entregas
WHERE data_compra BETWEEN '2017-01-01' AND '2018-08-31';
