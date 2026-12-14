USE supply_chain_analytics_clean;

-- Product-level sales demand analysis

SELECT
    s.product_id,
    p.product_name,
    p.category,
    COUNT(DISTINCT s.order_id) AS total_orders,
    SUM(s.quantity) AS total_quantity_sold,
    ROUND(AVG(s.quantity), 2) AS avg_quantity_per_order
FROM clean_sales_orders s
LEFT JOIN clean_products p
    ON s.product_id = p.product_id
GROUP BY
    s.product_id,
    p.product_name,
    p.category
ORDER BY total_quantity_sold DESC;