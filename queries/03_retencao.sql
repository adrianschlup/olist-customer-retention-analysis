


-- Perfil dos clientes que compraram mais de uma vez
-- Categorias mais compradas, avaliação média na primeira compra, tempo até recompra
WITH compras_por_cliente AS (
    SELECT 
        c.customer_unique_id,
        COUNT(DISTINCT o.order_id)                                    AS total_compras,
        MIN(o.order_purchase_timestamp)                               AS primeira_compra,
        MAX(o.order_purchase_timestamp)                               AS ultima_compra
    FROM customers c
    JOIN orders o ON c.customer_id = o.customer_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
    HAVING COUNT(DISTINCT o.order_id) > 1
),
primeira_avaliacao AS (
    SELECT 
        c.customer_unique_id,
        r.review_score
    FROM customers c
    JOIN orders o        ON c.customer_id = o.order_id
    JOIN order_reviews r ON o.order_id    = r.order_id
    WHERE o.order_purchase_timestamp = (
        SELECT MIN(o2.order_purchase_timestamp)
        FROM orders o2
        JOIN customers c2 ON o2.customer_id = c2.customer_id
        WHERE c2.customer_unique_id = c.customer_unique_id
    )
)
SELECT 
    ROUND(AVG(total_compras), 2)                                      AS media_compras,
    ROUND(AVG(EXTRACT(DAY FROM (ultima_compra - primeira_compra))), 0) AS dias_medio_entre_compras,
    COUNT(*)                                                           AS total_clientes_recorrentes
FROM compras_por_cliente;



-- Ticket médio de clientes recorrentes vs não recorrentes
WITH perfil_cliente AS (
    SELECT 
        c.customer_unique_id,
        COUNT(DISTINCT o.order_id)        AS total_compras,
        SUM(oi.price + oi.freight_value)  AS valor_total_gasto
    FROM customers c
    JOIN orders o        ON c.customer_id  = o.customer_id
    JOIN order_items oi  ON o.order_id     = oi.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
)
SELECT 
    CASE 
        WHEN total_compras = 1 THEN 'Compra única'
        ELSE 'Recorrente'
    END                                           AS perfil,
    COUNT(*)                                      AS total_clientes,
    ROUND(AVG(valor_total_gasto), 2)              AS ticket_medio,
    ROUND(AVG(valor_total_gasto / total_compras), 2) AS ticket_medio_por_pedido
FROM perfil_cliente
GROUP BY perfil
ORDER BY ticket_medio DESC;



-- Análise de cohort por mês da primeira compra
WITH primeira_compra AS (
    SELECT
        c.customer_unique_id,
        DATE_TRUNC('month', MIN(o.order_purchase_timestamp)) AS cohort_mes
    FROM customers c
    JOIN orders o ON c.customer_id = o.customer_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
),
compras_seguintes AS (
    SELECT
        c.customer_unique_id,
        DATE_TRUNC('month', o.order_purchase_timestamp) AS mes_compra
    FROM customers c
    JOIN orders o ON c.customer_id = o.customer_id
    WHERE o.order_status = 'delivered'
)
SELECT
    pc.cohort_mes,
    COUNT(DISTINCT pc.customer_unique_id)                    AS clientes_cohort,
    COUNT(DISTINCT cs.customer_unique_id)                    AS clientes_retornaram,
    ROUND(COUNT(DISTINCT cs.customer_unique_id) * 100.0 /
          COUNT(DISTINCT pc.customer_unique_id), 2)          AS taxa_retorno
FROM primeira_compra pc
LEFT JOIN compras_seguintes cs
       ON pc.customer_unique_id = cs.customer_unique_id
      AND cs.mes_compra > pc.cohort_mes
GROUP BY pc.cohort_mes
ORDER BY pc.cohort_mes;