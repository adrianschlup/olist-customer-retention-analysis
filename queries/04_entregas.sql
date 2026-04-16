-- Distribuição de pedidos por prazo real de entrega em dias
SELECT 
    CASE 
        WHEN EXTRACT(DAY FROM (order_delivered_customer_date - order_purchase_timestamp)) <= 7  
            THEN '0 a 7 dias'
        WHEN EXTRACT(DAY FROM (order_delivered_customer_date - order_purchase_timestamp)) <= 14 
            THEN '8 a 14 dias'
        WHEN EXTRACT(DAY FROM (order_delivered_customer_date - order_purchase_timestamp)) <= 30 
            THEN '15 a 30 dias'
        ELSE 'Acima de 30 dias'
    END                                                                AS faixa_entrega,
    COUNT(*)                                                           AS total_pedidos,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2)                AS percentual,
    ROUND(AVG(EXTRACT(DAY FROM (order_delivered_customer_date - order_purchase_timestamp))), 1) AS media_dias
FROM orders
WHERE order_status = 'delivered'
  AND order_delivered_customer_date IS NOT NULL
  AND order_purchase_timestamp IS NOT NULL
GROUP BY faixa_entrega
ORDER BY media_dias;


-- Volume e proporção de pedidos com atraso
SELECT 
    CASE 
        WHEN order_delivered_customer_date <= order_estimated_delivery_date 
            THEN 'No prazo'
        ELSE 'Atrasado'
    END AS status_entrega,
    COUNT(*)                                                       AS total_pedidos,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2)            AS percentual
FROM orders
WHERE order_status = 'delivered'
  AND order_delivered_customer_date IS NOT NULL
GROUP BY status_entrega
ORDER BY total_pedidos DESC;



-- Relação entre atraso na entrega e avaliação
SELECT 
    CASE 
        WHEN o.order_delivered_customer_date <= o.order_estimated_delivery_date 
            THEN 'Entregue no prazo'
        WHEN o.order_delivered_customer_date <= o.order_estimated_delivery_date + INTERVAL '7 days' 
            THEN 'Atraso até 7 dias'
        WHEN o.order_delivered_customer_date <= o.order_estimated_delivery_date + INTERVAL '14 days' 
            THEN 'Atraso 8 a 14 dias'
        WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date + INTERVAL '14 days' 
            THEN 'Atraso acima de 14 dias'
        ELSE 'Sem data de entrega'
    END AS faixa_atraso,
    COUNT(*)                                                                    AS total_pedidos,
    ROUND(AVG(r.review_score), 2)                                               AS media_avaliacao,
    SUM(CASE WHEN r.review_score <= 2 THEN 1 ELSE 0 END)                        AS total_negativas,
    ROUND(SUM(CASE WHEN r.review_score <= 2 THEN 1 ELSE 0 END) * 100.0 
          / COUNT(*), 2)                                                         AS pct_negativas
FROM orders o
JOIN order_reviews r ON o.order_id = r.order_id
WHERE o.order_status = 'delivered'
GROUP BY faixa_atraso
ORDER BY pct_negativas DESC;



-- Média e mediana de avaliações por categoria de produto
SELECT 
    COALESCE(t.product_category_name_english, p.product_category_name, 'Sem categoria') AS categoria,
    COUNT(r.review_score)                                                                 AS total_avaliacoes,
    ROUND(AVG(r.review_score), 2)                                                         AS media,
    PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY r.review_score)                          AS mediana
FROM order_reviews r
JOIN orders o        ON r.order_id   = o.order_id
JOIN order_items oi  ON o.order_id   = oi.order_id
JOIN products p      ON oi.product_id = p.product_id
LEFT JOIN product_category_name_translation t 
                     ON p.product_category_name = t.product_category_name
GROUP BY categoria
ORDER BY media DESC;



-- Categorias com maior proporção de avaliações negativas (notas 1 e 2)
-- Filtrando categorias com mínimo de 100 avaliações para relevância estatística
SELECT 
    COALESCE(t.product_category_name_english, p.product_category_name, 'Sem categoria') AS categoria,
    COUNT(r.review_score)                                                                 AS total_avaliacoes,
    SUM(CASE WHEN r.review_score <= 2 THEN 1 ELSE 0 END)                                 AS avaliacoes_negativas,
    ROUND(SUM(CASE WHEN r.review_score <= 2 THEN 1 ELSE 0 END) * 100.0 
          / COUNT(r.review_score), 2)                                                     AS pct_negativas
FROM order_reviews r
JOIN orders o       ON r.order_id    = o.order_id
JOIN order_items oi ON o.order_id    = oi.order_id
JOIN products p     ON oi.product_id = p.product_id
LEFT JOIN product_category_name_translation t 
                    ON p.product_category_name = t.product_category_name
GROUP BY categoria
HAVING COUNT(r.review_score) >= 100
ORDER BY pct_negativas DESC;



-- Produtos com maior proporção de avaliações negativas
-- Mínimo de 10 avaliações para filtrar produtos com volume irrelevante
SELECT 
    p.product_id,
    COALESCE(t.product_category_name_english, p.product_category_name, 'Sem categoria') AS categoria,
    COUNT(r.review_score)                                                                 AS total_avaliacoes,
    SUM(CASE WHEN r.review_score <= 2 THEN 1 ELSE 0 END)                                 AS total_negativas,
    ROUND(SUM(CASE WHEN r.review_score <= 2 THEN 1 ELSE 0 END) * 100.0 
          / COUNT(r.review_score), 2)                                                     AS pct_negativas
FROM order_reviews r
JOIN orders o       ON r.order_id     = o.order_id
JOIN order_items oi ON o.order_id     = oi.order_id
JOIN products p     ON oi.product_id  = p.product_id
LEFT JOIN product_category_name_translation t 
                    ON p.product_category_name = t.product_category_name
GROUP BY p.product_id, categoria
HAVING COUNT(r.review_score) >= 15
ORDER BY pct_negativas   DESC;


-- Desempenho por estado: volume, ticket médio, prazo e taxa de atraso
SELECT
    c.customer_state                                                         AS estado,
    COUNT(DISTINCT o.order_id)                                               AS total_pedidos,
    ROUND(AVG(oi.price + oi.freight_value), 2)                               AS ticket_medio,
    ROUND(AVG(EXTRACT(DAY FROM (o.order_delivered_customer_date 
                              - o.order_purchase_timestamp))), 1)            AS prazo_medio_dias,
    ROUND(SUM(CASE WHEN o.order_delivered_customer_date 
                      > o.order_estimated_delivery_date THEN 1 ELSE 0 END) 
          * 100.0 / COUNT(*), 2)                                             AS pct_atraso,
    ROUND(AVG(r.review_score), 2)                                            AS media_avaliacao
FROM orders o
JOIN customers c    ON o.customer_id  = c.customer_id
JOIN order_items oi ON o.order_id     = oi.order_id
JOIN order_reviews r ON o.order_id   = r.order_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
GROUP BY estado
ORDER BY total_pedidos DESC;














