SELECT 'customers' AS tabela, COUNT(*) AS total_linhas FROM customers
UNION ALL
SELECT 'sellers', COUNT(*) FROM sellers
UNION ALL
SELECT 'products', COUNT(*) FROM products
UNION ALL
SELECT 'product_category_name_translation', COUNT(*) FROM product_category_name_translation
UNION ALL
SELECT 'geolocation', COUNT(*) FROM geolocation
UNION ALL
SELECT 'orders', COUNT(*) FROM orders
UNION ALL
SELECT 'order_items', COUNT(*) FROM order_items
UNION ALL
SELECT 'order_payments', COUNT(*) FROM order_payments
UNION ALL
SELECT 'order_reviews', COUNT(*) FROM order_reviews
ORDER BY tabela;



-- Qual o período coberto e volume de pedidos por ano
SELECT 
    EXTRACT(YEAR FROM order_purchase_timestamp) AS ano,
    COUNT(*) AS total_pedidos,
    COUNT(DISTINCT customer_id) AS clientes_unicos
FROM orders
GROUP BY ano
ORDER BY ano;



-- Qual o status dos pedidos — quantos foram entregues, cancelados, etc
SELECT 
    order_status,
    COUNT(*) AS total,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2) AS percentual
FROM orders
GROUP BY order_status
ORDER BY total DESC;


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


-- Distribuição de pedidos por mês -- entender sazonalidade e crescimento
SELECT 
    DATE_TRUNC('month', order_purchase_timestamp) AS mes,
    COUNT(*) AS total_pedidos
FROM orders
WHERE order_status = 'delivered'
GROUP BY mes
ORDER BY mes;


-- Taxa de recompra -- percentual de clientes que compraram mais de uma vez
SELECT 
    compras,
    COUNT(*) AS total_clientes,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2) AS percentual
FROM (
    SELECT 
        customer_unique_id,
        COUNT(*) AS compras
    FROM customers c
    JOIN orders o ON c.customer_id = o.customer_id
    GROUP BY customer_unique_id
) t
GROUP BY compras
ORDER BY compras;


















