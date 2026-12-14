
-- ============================================================
-- PROJECT: SUPPLY CHAIN ANALYTICS
-- PHASE 5: EXPLORATORY DATA ANALYSIS
-- DATABASE: supply_chain_analytics_clean
-- MYSQL: 8.0+
-- ============================================================

USE supply_chain_analytics_clean;


-- ============================================================
-- 1. BUSINESS OVERVIEW
-- ============================================================

SELECT
    (SELECT COUNT(*) FROM clean_products) AS total_products,
    (SELECT COUNT(*) FROM clean_suppliers) AS total_suppliers,
    (SELECT COUNT(*) FROM clean_warehouses) AS total_warehouses,
    (SELECT COUNT(DISTINCT order_id) FROM clean_sales_orders) AS total_sales_orders,
    (SELECT SUM(quantity) FROM clean_sales_orders) AS total_units_sold,
    (SELECT COUNT(*) FROM clean_purchase_orders) AS total_purchase_orders,
    (SELECT COUNT(*) FROM clean_returns) AS total_return_records;


-- ============================================================
-- 2. INVENTORY HEALTH ANALYSIS
-- ============================================================

WITH ranked_inventory AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY product_id, warehouse_id
            ORDER BY inventory_date DESC
        ) AS rn
    FROM clean_inventory
    WHERE inventory_date IS NOT NULL
)

SELECT
    warehouse_id,
    COUNT(*) AS product_records,
    SUM(stock_on_hand) AS total_stock_units,

    SUM(CASE
        WHEN stock_on_hand < reorder_point THEN 1
        ELSE 0
    END) AS below_reorder_products,

    SUM(CASE
        WHEN stock_on_hand < safety_stock THEN 1
        ELSE 0
    END) AS below_safety_stock_products,

    SUM(CASE
        WHEN stock_on_hand = 0 THEN 1
        ELSE 0
    END) AS out_of_stock_products

FROM ranked_inventory
WHERE rn = 1
GROUP BY warehouse_id
ORDER BY below_reorder_products DESC;


-- ============================================================
-- 3. INVENTORY VALUATION BY WAREHOUSE
-- ============================================================

WITH ranked_inventory AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY product_id, warehouse_id
            ORDER BY inventory_date DESC
        ) AS rn
    FROM clean_inventory
    WHERE inventory_date IS NOT NULL
)

SELECT
    i.warehouse_id,
    w.warehouse_name,
    COUNT(*) AS product_records,
    SUM(i.stock_on_hand) AS total_stock_units,

    ROUND(
        SUM(i.stock_on_hand * p.unit_cost), 2
    ) AS inventory_cost_value,

    ROUND(
        SUM(i.stock_on_hand * p.unit_price), 2
    ) AS potential_selling_value

FROM ranked_inventory i

LEFT JOIN clean_products p
    ON i.product_id = p.product_id

LEFT JOIN clean_warehouses w
    ON i.warehouse_id = w.warehouse_id

WHERE i.rn = 1

GROUP BY
    i.warehouse_id,
    w.warehouse_name

ORDER BY inventory_cost_value DESC;


-- ============================================================
-- 4. PRODUCT SALES PERFORMANCE
-- ============================================================

SELECT
    p.product_id,
    p.product_name,
    p.category,

    SUM(s.quantity) AS units_sold,

    ROUND(
        SUM(s.quantity * p.unit_price), 2
    ) AS estimated_sales_value,

    ROUND(
        SUM(s.quantity * (p.unit_price - p.unit_cost)), 2
    ) AS estimated_gross_profit,

    ROUND(
        100.0 * SUM(s.quantity * (p.unit_price - p.unit_cost))
        / NULLIF(SUM(s.quantity * p.unit_price), 0), 2
    ) AS estimated_gross_margin_pct

FROM clean_sales_orders s

INNER JOIN clean_products p
    ON s.product_id = p.product_id

GROUP BY
    p.product_id,
    p.product_name,
    p.category

ORDER BY estimated_sales_value DESC;


-- ============================================================
-- 5. CATEGORY PERFORMANCE
-- ============================================================

SELECT
    p.category,

    SUM(s.quantity) AS total_units_sold,

    ROUND(
        SUM(s.quantity * p.unit_price), 2
    ) AS estimated_sales_value,

    ROUND(
        SUM(s.quantity * (p.unit_price - p.unit_cost)), 2
    ) AS estimated_gross_profit,

    COUNT(DISTINCT s.order_id) AS total_orders

FROM clean_sales_orders s

INNER JOIN clean_products p
    ON s.product_id = p.product_id

GROUP BY p.category

ORDER BY estimated_sales_value DESC;


-- ============================================================
-- 6. MONTHLY SALES TREND
-- ============================================================

SELECT
    DATE_FORMAT(order_date, '%Y-%m') AS sales_month,

    COUNT(DISTINCT order_id) AS total_orders,

    SUM(quantity) AS total_units_sold,

    ROUND(
        SUM(quantity * p.unit_price), 2
    ) AS estimated_sales_value,

    ROUND(
        SUM(quantity * (p.unit_price - p.unit_cost)), 2
    ) AS estimated_gross_profit

FROM clean_sales_orders s

INNER JOIN clean_products p
    ON s.product_id = p.product_id

WHERE order_date IS NOT NULL

GROUP BY DATE_FORMAT(order_date, '%Y-%m')

ORDER BY sales_month;


-- ============================================================
-- 7. SUPPLIER PERFORMANCE ANALYSIS
-- ============================================================

SELECT
    sp.supplier_id,
    sp.supplier_name,
    sp.country,
    sp.lead_time_days,
    sp.reliability_score,

    COUNT(po.po_id) AS total_purchase_orders,

    SUM(po.quantity_ordered) AS total_units_ordered,

    SUM(po.quantity_received) AS total_units_received,

    ROUND(
        100.0 * SUM(po.quantity_received)
        / NULLIF(SUM(po.quantity_ordered), 0), 2
    ) AS fulfillment_rate_pct,

    ROUND(AVG(
        CASE
            WHEN po.actual_delivery_date IS NOT NULL
             AND po.expected_delivery_date IS NOT NULL
            THEN DATEDIFF(
                po.actual_delivery_date,
                po.expected_delivery_date
            )
        END
    ), 2) AS avg_delivery_variance_days

FROM clean_suppliers sp

LEFT JOIN clean_purchase_orders po
    ON sp.supplier_id = po.supplier_id

GROUP BY
    sp.supplier_id,
    sp.supplier_name,
    sp.country,
    sp.lead_time_days,
    sp.reliability_score

ORDER BY fulfillment_rate_pct DESC;


-- ============================================================
-- 8. PURCHASE ORDER DELIVERY PERFORMANCE
-- ============================================================

SELECT
    supplier_id,

    COUNT(*) AS total_orders,

    SUM(CASE
        WHEN actual_delivery_date IS NULL THEN 1
        ELSE 0
    END) AS pending_deliveries,

    SUM(CASE
        WHEN actual_delivery_date <= expected_delivery_date THEN 1
        ELSE 0
    END) AS on_time_deliveries,

    SUM(CASE
        WHEN actual_delivery_date > expected_delivery_date THEN 1
        ELSE 0
    END) AS late_deliveries,

    ROUND(AVG(
        CASE
            WHEN actual_delivery_date IS NOT NULL
             AND expected_delivery_date IS NOT NULL
            THEN DATEDIFF(
                actual_delivery_date,
                expected_delivery_date
            )
        END
    ), 2) AS avg_delivery_delay_days

FROM clean_purchase_orders

GROUP BY supplier_id

ORDER BY late_deliveries DESC;


-- ============================================================
-- 9. RETURNS ANALYSIS
-- ============================================================

SELECT
    r.reason,
    COUNT(*) AS return_records,
    SUM(r.quantity) AS returned_units,

    COUNT(DISTINCT r.order_id) AS affected_orders

FROM clean_returns r

GROUP BY r.reason

ORDER BY returned_units DESC;


-- ============================================================
-- 10. WAREHOUSE PERFORMANCE
-- ============================================================

WITH ranked_inventory AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY product_id, warehouse_id
            ORDER BY inventory_date DESC
        ) AS rn
    FROM clean_inventory
    WHERE inventory_date IS NOT NULL
)

SELECT
    w.warehouse_id,
    w.warehouse_name,
    w.location,
    w.capacity,

    COALESCE(SUM(i.stock_on_hand), 0) AS total_stock_units,

    ROUND(
        100.0 * COALESCE(SUM(i.stock_on_hand), 0)
        / NULLIF(w.capacity, 0), 2
    ) AS indicative_capacity_utilization_pct

FROM clean_warehouses w

LEFT JOIN ranked_inventory i
    ON w.warehouse_id = i.warehouse_id
    AND i.rn = 1

GROUP BY
    w.warehouse_id,
    w.warehouse_name,
    w.location,
    w.capacity

ORDER BY indicative_capacity_utilization_pct DESC;


-- ============================================================
-- 11. PRODUCT PROFITABILITY RANKING
-- ============================================================

WITH product_profit AS (
    SELECT
        p.product_id,
        p.product_name,
        p.category,

        SUM(s.quantity) AS units_sold,

        SUM(s.quantity * p.unit_price) AS sales_value,

        SUM(
            s.quantity * (p.unit_price - p.unit_cost)
        ) AS gross_profit

    FROM clean_sales_orders s

    INNER JOIN clean_products p
        ON s.product_id = p.product_id

    GROUP BY
        p.product_id,
        p.product_name,
        p.category
)

SELECT
    product_id,
    product_name,
    category,
    units_sold,

    ROUND(sales_value, 2) AS estimated_sales_value,

    ROUND(gross_profit, 2) AS estimated_gross_profit,

    DENSE_RANK() OVER (
        ORDER BY gross_profit DESC
    ) AS profitability_rank

FROM product_profit

ORDER BY profitability_rank;


-- ============================================================
-- END OF PHASE 5
-- ============================================================
