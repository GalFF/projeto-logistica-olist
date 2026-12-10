-- ANÁLISE 3: Prazo prometido x prazo real
-- PERGUNTA: a diferença de atraso entre estados vem do tempo de entrega ou do prazo prometido?
-- PERÍODO: jan/2017 a ago/2018, pedidos entregues. Estados com 100+ pedidos.
-- COMO LER: prazo_prometido = dias entre a compra e a data prometida (dias_entrega - dias_atraso);
--           folga_media = prazo_prometido - prazo_real.
-- CONCLUSÃO:
-- O prazo prometido explica boa parte da diferença. Dos 9 estados com folga de até 11,2 dias,
-- 7 têm atraso acima de 12% (AL, MA, PI, CE, SE, BA e ES); as exceções são SP (5,9%) e MS (11,6%).
-- AL e MA têm as menores folgas (8,6 e 9,4 dias) e os maiores atrasos (24,0% e 19,6%).
-- AM e RO têm transporte longo (23,4 e 16,5 dias), mas prometem cerca de 20 dias de folga
-- e quase não atrasam.
-- RJ e RS entregam em 15,2 dias; o RJ promete 26,9 dias e o RS 29,1, e o RJ atrasa 13,5% contra 7,2%.
-- Limite: a folga média não explica tudo (MG e PR têm a mesma folga de PB e PE, 13,2 dias,
-- e atrasam cerca de metade).
-- Hipótese não testada: rotas longas têm mais variação no tempo de entrega.
-- Cuidado: é associação, não causa comprovada; o dataset não diz como cada prazo foi definido.

SELECT
  estado_cliente,
  COUNT(*) AS pedidos,
  ROUND(AVG(dias_entrega - dias_atraso), 1)  AS prazo_prometido,
  ROUND(AVG(dias_entrega), 1)                AS prazo_real,
  ROUND(AVG(dias_entrega - dias_atraso) - AVG(dias_entrega), 1) AS folga_media,
  ROUND(100 * COUNTIF(status_entrega = 'Atrasado') / COUNT(*), 1) AS pct_atraso
FROM olist.vw_entregas
WHERE data_compra BETWEEN '2017-01-01' AND '2018-08-31'
GROUP BY estado_cliente
HAVING COUNT(*) >= 100
ORDER BY pct_atraso DESC;
