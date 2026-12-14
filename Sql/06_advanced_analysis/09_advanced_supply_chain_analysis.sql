
-- ============================================================
-- PROJECT: SUPPLY CHAIN ANALYTICS
-- PHASE 6: ADVANCED SUPPLY CHAIN ANALYSIS
-- DATABASE: supply_chain_analytics_clean
-- MYSQL: 8.0+
-- ============================================================

USE supply_chain_analytics_clean;


-- ============================================================
-- 1. ABC INVENTORY CLASSIFICATION
-- Identify high-value inventory using Pareto analysis
-- ============================================================

WITH latest_inventory AS (
    SELECT
        product_id,
        warehouse_id,
        stock_on_hand,
        inventory_date,
        ROW_NUMBER() OVER (
            PARTITION BY product_id, warehouse_id
            ORDER BY inventory_date DESC, inventory_id DESC
        ) AS rn
    FROM clean_inventory
    WHERE inventory_date IS NOT NULL
),

inventory_value AS (
    SELECT
        i.product_id,
        p.product_name,
        p.category,
        SUM(i.stock_on_hand * p.unit_cost) AS inventory_value
    FROM latest_inventory i
    INNER JOIN clean_products p
        ON i.product_id = p.product_id
    WHERE i.rn = 1
    GROUP BY
        i.product_id,
        p.product_name,
        p.category
),

ranked_inventory AS (
    SELECT
        *,
        SUM(inventory_value) OVER (
            ORDER BY inventory_value DESC, product_id
        ) AS cumulative_value,

        SUM(inventory_value) OVER () AS total_inventory_value

    FROM inventory_value
)

SELECT
    product_id,
    product_name,
    category,
    ROUND(inventory_value, 2) AS inventory_value,

    ROUND(
        100.0 * inventory_value /
        NULLIF(total_inventory_value, 0), 2
    ) AS value_contribution_pct,

    ROUND(
        100.0 * cumulative_value /
        NULLIF(total_inventory_value, 0), 2
    ) AS cumulative_contribution_pct,

    CASE
        WHEN cumulative_value / NULLIF(total_inventory_value, 0) <= 0.80
            THEN 'A - HIGH VALUE'
        WHEN cumulative_value / NULLIF(total_inventory_value, 0) <= 0.95
            THEN 'B - MEDIUM VALUE'
        ELSE 'C - LOW VALUE'
    END AS abc_category

FROM ranked_inventory
ORDER BY inventory_value DESC;


-- ============================================================
-- 2. MONTH-OVER-MONTH SALES GROWTH
-- ============================================================

WITH monthly_sales AS (
    SELECT
        DATE_FORMAT(s.order_date, '%Y-%m') AS sales_month,
        SUM(s.quantity * p.unit_price) AS sales_value
    FROM clean_sales_orders s
    INNER JOIN clean_products p
        ON s.product_id = p.product_id
    WHERE s.order_date IS NOT NULL
    GROUP BY DATE_FORMAT(s.order_date, '%Y-%m')
),

sales_growth AS (
    SELECT
        sales_month,
        sales_value,

        LAG(sales_value) OVER (
            ORDER BY sales_month
        ) AS previous_month_sales

    FROM monthly_sales
)

SELECT
    sales_month,
    ROUND(sales_value, 2) AS current_month_sales,
    ROUND(previous_month_sales, 2) AS previous_month_sales,

    ROUND(
        100.0 * (sales_value - previous_month_sales)
        / NULLIF(previous_month_sales, 0), 2
    ) AS mom_growth_pct

FROM sales_growth
ORDER BY sales_month;


-- ============================================================
-- 3. THREE-MONTH MOVING AVERAGE OF SALES
-- ============================================================

WITH monthly_sales AS (
    SELECT
        DATE_FORMAT(s.order_date, '%Y-%m') AS sales_month,
        SUM(s.quantity * p.unit_price) AS sales_value
    FROM clean_sales_orders s
    INNER JOIN clean_products p
        ON s.product_id = p.product_id
    WHERE s.order_date IS NOT NULL
    GROUP BY DATE_FORMAT(s.order_date, '%Y-%m')
)

SELECT
    sales_month,
    ROUND(sales_value, 2) AS monthly_sales,

    ROUND(
        AVG(sales_value) OVER (
            ORDER BY sales_month
            ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
        ), 2
    ) AS three_month_moving_average

FROM monthly_sales
ORDER BY sales_month;


-- ============================================================
-- 4. SUPPLIER RISK CLASSIFICATION
-- ============================================================

WITH supplier_metrics AS (
    SELECT
        sp.supplier_id,
        sp.supplier_name,
        sp.reliability_score,
        sp.lead_time_days,

        COUNT(po.po_id) AS total_purchase_orders,

        SUM(CASE
            WHEN po.actual_delivery_date IS NOT NULL
             AND po.expected_delivery_date IS NOT NULL
             AND po.actual_delivery_date > po.expected_delivery_date
            THEN 1 ELSE 0
        END) AS late_deliveries,

        AVG(CASE
            WHEN po.actual_delivery_date IS NOT NULL
             AND po.expected_delivery_date IS NOT NULL
            THEN DATEDIFF(
                po.actual_delivery_date,
                po.expected_delivery_date
            )
        END) AS avg_delivery_variance

    FROM clean_suppliers sp
    LEFT JOIN clean_purchase_orders po
        ON sp.supplier_id = po.supplier_id

    GROUP BY
        sp.supplier_id,
        sp.supplier_name,
        sp.reliability_score,
        sp.lead_time_days
)

SELECT
    *,
    ROUND(
        100.0 * late_deliveries /
        NULLIF(total_purchase_orders, 0), 2
    ) AS late_delivery_rate_pct,

    CASE
        WHEN total_purchase_orders = 0
            THEN 'INSUFFICIENT DATA'
        WHEN reliability_score < 70
          OR 100.0 * late_deliveries /
             NULLIF(total_purchase_orders, 0) > 30
            THEN 'HIGH RISK'
        WHEN reliability_score < 85
          OR 100.0 * late_deliveries /
             NULLIF(total_purchase_orders, 0) > 15
            THEN 'MEDIUM RISK'
        ELSE 'LOW RISK'
    END AS supplier_risk_category

FROM supplier_metrics
ORDER BY late_delivery_rate_pct DESC;


-- ============================================================
-- 5. INVENTORY REORDER PRIORITY
-- ============================================================

WITH latest_inventory AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY product_id, warehouse_id
            ORDER BY inventory_date DESC, inventory_id DESC
        ) AS rn
    FROM clean_inventory
    WHERE inventory_date IS NOT NULL
),

inventory_status AS (
    SELECT
        i.product_id,
        p.product_name,
        i.warehouse_id,
        i.stock_on_hand,
        i.reorder_point,
        i.safety_stock,
        p.unit_cost,

        CASE
            WHEN i.stock_on_hand IS NULL
                THEN 'UNKNOWN STOCK'
            WHEN i.stock_on_hand <= 0
                THEN 'OUT OF STOCK'
            WHEN i.stock_on_hand < i.safety_stock
                THEN 'CRITICAL'
            WHEN i.stock_on_hand < i.reorder_point
                THEN 'REORDER REQUIRED'
            ELSE 'HEALTHY'
        END AS reorder_status

    FROM latest_inventory i
    INNER JOIN clean_products p
        ON i.product_id = p.product_id
    WHERE i.rn = 1
)

SELECT
    product_id,
    product_name,
    warehouse_id,
    stock_on_hand,
    reorder_point,
    safety_stock,

    reorder_point - stock_on_hand AS reorder_gap,

    ROUND(
        (reorder_point - stock_on_hand) * unit_cost, 2
    ) AS estimated_replenishment_value,

    reorder_status

FROM inventory_status

WHERE reorder_status IN (
    'OUT OF STOCK',
    'CRITICAL',
    'REORDER REQUIRED'
)

ORDER BY
    CASE reorder_status
        WHEN 'OUT OF STOCK' THEN 1
        WHEN 'CRITICAL' THEN 2
        WHEN 'REORDER REQUIRED' THEN 3
    END,
    reorder_gap DESC;


-- ============================================================
-- 6. PRODUCT DEMAND CONTRIBUTION
-- ============================================================

WITH product_demand AS (
    SELECT
        p.product_id,
        p.product_name,
        p.category,

        SUM(s.quantity) AS total_units_sold,

        SUM(s.quantity * p.unit_price) AS sales_value

    FROM clean_sales_orders s
    INNER JOIN clean_products p
        ON s.product_id = p.product_id

    GROUP BY
        p.product_id,
        p.product_name,
        p.category
),

demand_ranking AS (
    SELECT
        *,
        SUM(total_units_sold) OVER (
            ORDER BY total_units_sold DESC, product_id
        ) AS cumulative_demand,

        SUM(total_units_sold) OVER () AS total_demand

    FROM product_demand
)

SELECT
    product_id,
    product_name,
    category,
    total_units_sold,

    ROUND(
        100.0 * total_units_sold /
        NULLIF(total_demand, 0), 2
    ) AS demand_contribution_pct,

    ROUND(
        100.0 * cumulative_demand /
        NULLIF(total_demand, 0), 2
    ) AS cumulative_demand_pct,

    CASE
        WHEN cumulative_demand / NULLIF(total_demand, 0) <= 0.80
            THEN 'HIGH DEMAND'
        WHEN cumulative_demand / NULLIF(total_demand, 0) <= 0.95
            THEN 'MEDIUM DEMAND'
        ELSE 'LOW DEMAND'
    END AS demand_segment

FROM demand_ranking
ORDER BY total_units_sold DESC;


-- ============================================================
-- 7. PURCHASE ORDER FULFILLMENT GAP
-- ============================================================

SELECT
    supplier_id,

    COUNT(*) AS purchase_orders,

    SUM(quantity_ordered) AS total_ordered,

    SUM(quantity_received) AS total_received,

    SUM(
        quantity_ordered - COALESCE(quantity_received, 0)
    ) AS total_unfulfilled_units,

    ROUND(
        100.0 * SUM(
            quantity_ordered - COALESCE(quantity_received, 0)
        ) / NULLIF(SUM(quantity_ordered), 0), 2
    ) AS unfulfilled_percentage

FROM clean_purchase_orders

WHERE quantity_ordered IS NOT NULL
  AND quantity_ordered >= 0
  AND (quantity_received IS NULL OR quantity_received >= 0)

GROUP BY supplier_id

ORDER BY total_unfulfilled_units DESC;


-- ============================================================
-- 8. RETURN RATE BY PRODUCT
-- ============================================================

WITH sales_quantity AS (
    SELECT
        product_id,
        SUM(quantity) AS total_units_sold
    FROM clean_sales_orders
    GROUP BY product_id
),

return_quantity AS (
    SELECT
        product_id,
        SUM(quantity) AS total_units_returned
    FROM clean_returns
    GROUP BY product_id
)

SELECT
    p.product_id,
    p.product_name,
    p.category,

    COALESCE(s.total_units_sold, 0) AS total_units_sold,

    COALESCE(r.total_units_returned, 0) AS total_units_returned,

    ROUND(
        100.0 * COALESCE(r.total_units_returned, 0)
        / NULLIF(s.total_units_sold, 0), 2
    ) AS return_rate_pct

FROM clean_products p

LEFT JOIN sales_quantity s
    ON p.product_id = s.product_id

LEFT JOIN return_quantity r
    ON p.product_id = r.product_id

ORDER BY return_rate_pct DESC;


-- ============================================================
-- 9. WAREHOUSE STOCK DISTRIBUTION
-- ============================================================

WITH latest_inventory AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY product_id, warehouse_id
            ORDER BY inventory_date DESC, inventory_id DESC
        ) AS rn
    FROM clean_inventory
    WHERE inventory_date IS NOT NULL
),

warehouse_stock AS (
    SELECT
        warehouse_id,
        SUM(stock_on_hand) AS total_stock,
        COUNT(DISTINCT product_id) AS distinct_products
    FROM latest_inventory
    WHERE rn = 1
    GROUP BY warehouse_id
)

SELECT
    w.warehouse_id,
    w.warehouse_name,
    w.location,

    COALESCE(ws.total_stock, 0) AS total_stock,

    COALESCE(ws.distinct_products, 0) AS distinct_products,

    ROUND(
        100.0 * ws.total_stock /
        NULLIF(SUM(ws.total_stock) OVER (), 0), 2
    ) AS stock_distribution_pct

FROM clean_warehouses w

LEFT JOIN warehouse_stock ws
    ON w.warehouse_id = ws.warehouse_id

ORDER BY total_stock DESC;


-- ============================================================
-- END OF PHASE 6
-- ============================================================
