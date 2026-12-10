-- ANÁLISE 4: O atraso derruba a nota?
-- PERGUNTA: quanto a nota média cai conforme o atraso aumenta?
-- PERÍODO: jan/2017 a ago/2018, pedidos entregues (96.203; 643 sem avaliação).
-- CONCLUSÃO:
-- A nota média cai de 4,30 (no prazo) para 1,70 (atraso de mais de 7 dias), queda de 2,6 pontos.
-- A maior queda ocorre entre atrasos de até 3 dias (3,60) e de 4 a 7 dias (2,11): 1,49 ponto.
-- Notas baixas (2 ou menos): 9,2% no prazo, 24,0% (até 3 dias), 67,6% (4 a 7 dias)
-- e 79,2% (mais de 7 dias).
-- Os atrasos são 8,1% dos pedidos, mas respondem por cerca de um terço das notas baixas (estimativa).
-- Cuidado: é associação, não causa. 9,2% dos pedidos no prazo também têm nota baixa.

SELECT
  CASE
    WHEN status_entrega = 'No prazo' THEN '1. No prazo'
    WHEN dias_atraso <= 3 THEN '2. Atraso de até 3 dias'
    WHEN dias_atraso <= 7 THEN '3. Atraso de 4 a 7 dias'
    ELSE '4. Atraso de mais de 7 dias'
  END AS faixa_atraso,
  COUNT(*) AS pedidos,
  COUNT(nota) AS com_nota,
  ROUND(AVG(nota), 2) AS nota_media,
  ROUND(100 * COUNTIF(nota <= 2) / COUNT(nota), 1) AS pct_nota_baixa
FROM olist.vw_entregas
WHERE data_compra BETWEEN '2017-01-01' AND '2018-08-31'
GROUP BY faixa_atraso
ORDER BY faixa_atraso;
