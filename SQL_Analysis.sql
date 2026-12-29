
-- 1. Sales Performance KPIs

SELECT
    COUNT(DISTINCT oi.order_id) AS total_orders,
    COUNT(*) AS items_sold,
    SUM(oi.price) AS total_revenue,
    ROUND(SUM(oi.price) /
        NULLIF(COUNT(DISTINCT oi.order_id), 0), 2)
        AS average_order_value
FROM order_items oi
JOIN orders o ON oi.order_id = o.order_id
WHERE o.order_status = 'delivered';


-- 2. Monthly Revenue Trend

SELECT
    DATE_TRUNC('month', o.order_purchase_timestamp) AS month,
    SUM(oi.price) AS revenue
FROM order_items oi
JOIN orders o ON oi.order_id = o.order_id
WHERE o.order_status = 'delivered'
GROUP BY 1
ORDER BY 1;


-- 3. Top 10 Product Categories

SELECT
    COALESCE(ct.product_category_name_english, 'Unknown') AS category,
    SUM(oi.price) AS revenue
FROM order_items oi
JOIN orders o ON oi.order_id = o.order_id
JOIN products p ON oi.product_id = p.product_id
LEFT JOIN category_translation ct
    ON p.product_category_name = ct.product_category_name
WHERE o.order_status = 'delivered'
GROUP BY 1
ORDER BY revenue DESC
LIMIT 10;


-- 4. State-wise Revenue

SELECT
    c.customer_state,
    SUM(oi.price) AS revenue
FROM order_items oi
JOIN orders o ON oi.order_id = o.order_id
JOIN customers c ON o.customer_id = c.customer_id
WHERE o.order_status = 'delivered'
GROUP BY c.customer_state
ORDER BY revenue DESC;


-- 5. Payment Method Distribution

SELECT
    p.payment_type,
    SUM(p.payment_value) AS total_payment
FROM payments p
JOIN orders o ON p.order_id = o.order_id
WHERE o.order_status = 'delivered'
GROUP BY p.payment_type
ORDER BY total_payment DESC;


-- 6. Unique Customers

SELECT
    COUNT(DISTINCT c.customer_unique_id) AS unique_customers
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
WHERE o.order_status = 'delivered';


-- 7. Average Delivery Days

SELECT
    ROUND(AVG(
        order_delivered_customer_date::date -
        order_purchase_timestamp::date
    ), 2) AS average_delivery_days
FROM orders
WHERE order_status = 'delivered'
AND order_delivered_customer_date IS NOT NULL;
