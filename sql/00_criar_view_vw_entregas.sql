-- VIEW BASE DO PROJETO: olist.vw_entregas
-- Uma linha por pedido entregue, com prazos, frete, nota e status de entrega.
-- Os itens são agregados antes do join para não duplicar frete e valor
-- (um pedido pode ter vários itens em order_items).
-- Limitação: em pedidos com itens de mais de um vendedor, usa-se MIN(seller_id).
-- Observação: no sandbox do BigQuery, tabelas e views expiram após 60 dias.

CREATE OR REPLACE VIEW olist.vw_entregas AS
WITH itens AS (
  SELECT
    order_id,
    COUNT(*)            AS qtd_itens,
    SUM(price)          AS valor_produtos,
    SUM(freight_value)  AS valor_frete,
    MIN(seller_id)      AS seller_id
  FROM olist.order_items
  GROUP BY order_id
),
avaliacao AS (
  SELECT order_id, AVG(review_score) AS nota
  FROM olist.order_reviews
  GROUP BY order_id
)
SELECT
  o.order_id,
  c.customer_state                         AS estado_cliente,
  c.customer_city                          AS cidade_cliente,
  s.seller_state                           AS estado_vendedor,
  i.seller_id,
  i.qtd_itens,
  i.valor_produtos,
  i.valor_frete,
  SAFE_DIVIDE(i.valor_frete, i.valor_produtos + i.valor_frete) AS pct_frete,
  a.nota,
  DATE(o.order_purchase_timestamp)         AS data_compra,
  DATE_DIFF(DATE(o.order_delivered_customer_date),
            DATE(o.order_purchase_timestamp), DAY)      AS dias_entrega,
  DATE_DIFF(DATE(o.order_delivered_carrier_date),
            DATE(o.order_purchase_timestamp), DAY)      AS dias_ate_postagem,
  DATE_DIFF(DATE(o.order_delivered_customer_date),
            DATE(o.order_delivered_carrier_date), DAY)  AS dias_transporte,
  DATE_DIFF(DATE(o.order_delivered_customer_date),
            DATE(o.order_estimated_delivery_date), DAY) AS dias_atraso,
  CASE
    WHEN o.order_delivered_customer_date <= o.order_estimated_delivery_date
      THEN 'No prazo'
    ELSE 'Atrasado'
  END                                      AS status_entrega
FROM olist.orders o
JOIN olist.customers c USING (customer_id)
LEFT JOIN itens i USING (order_id)
LEFT JOIN olist.sellers s ON s.seller_id = i.seller_id
LEFT JOIN avaliacao a USING (order_id)
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL;
