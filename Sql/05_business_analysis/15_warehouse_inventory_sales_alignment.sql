
-- ============================================================
-- PROJECT: SUPPLY CHAIN ANALYTICS
-- PHASE 7: BUSINESS ANALYSIS
-- BUSINESS QUESTION 7:
-- ARE WAREHOUSE INVENTORY INVESTMENTS ALIGNED
-- WITH RECENT SALES PERFORMANCE?
-- DATABASE: supply_chain_analytics_clean
-- MYSQL: 8.0+
-- ============================================================

USE supply_chain_analytics_clean;


-- STEP 1: Identify the latest inventory record
-- for each product in each warehouse.

WITH latest_inventory AS (
    SELECT
        inventory_id,
        product_id,
        warehouse_id,
        inventory_date,
        stock_on_hand,

        ROW_NUMBER() OVER (
            PARTITION BY product_id, warehouse_id
            ORDER BY inventory_date DESC, inventory_id DESC
        ) AS row_num

    FROM clean_inventory
),


-- STEP 2: Calculate inventory investment
-- at warehouse level.

warehouse_inventory AS (
    SELECT
        li.warehouse_id,

        COUNT(DISTINCT li.product_id) AS inventory_products,

        SUM(li.stock_on_hand) AS current_stock_units,

        SUM(
            li.stock_on_hand * p.unit_cost
        ) AS inventory_value,

        MAX(li.inventory_date) AS latest_inventory_date

    FROM latest_inventory li

    INNER JOIN clean_products p
        ON li.product_id = p.product_id

    WHERE li.row_num = 1

    GROUP BY
        li.warehouse_id
),


-- STEP 3: Identify the latest sales date.

date_anchor AS (
    SELECT
        MAX(order_date) AS analysis_end_date
    FROM clean_sales_orders
),


-- STEP 4: Calculate warehouse sales
-- and estimated gross profit for the latest 90 days.

warehouse_sales AS (
    SELECT
        s.warehouse_id,

        COUNT(DISTINCT s.order_id) AS total_orders_90_days,

        COUNT(DISTINCT s.product_id) AS products_sold_90_days,

        SUM(s.quantity) AS units_sold_90_days,

        SUM(
            s.quantity * p.unit_price
        ) AS revenue_90_days,

        SUM(
            s.quantity * (p.unit_price - p.unit_cost)
        ) AS gross_profit_90_days

    FROM clean_sales_orders s

    INNER JOIN clean_products p
        ON s.product_id = p.product_id

    CROSS JOIN date_anchor d

    WHERE s.order_date BETWEEN
        DATE_SUB(d.analysis_end_date, INTERVAL 89 DAY)
        AND d.analysis_end_date

    GROUP BY
        s.warehouse_id
)


-- STEP 5: Compare warehouse inventory investment
-- with recent sales performance.

SELECT
    w.warehouse_id,
    w.warehouse_name,

    COALESCE(wi.inventory_products, 0) AS inventory_products,

    COALESCE(wi.current_stock_units, 0) AS current_stock_units,

    ROUND(
        COALESCE(wi.inventory_value, 0), 2
    ) AS inventory_value,

    COALESCE(ws.total_orders_90_days, 0) AS total_orders_90_days,

    COALESCE(ws.products_sold_90_days, 0) AS products_sold_90_days,

    COALESCE(ws.units_sold_90_days, 0) AS units_sold_90_days,

    ROUND(
        COALESCE(ws.revenue_90_days, 0), 2
    ) AS revenue_90_days,

    ROUND(
        COALESCE(ws.gross_profit_90_days, 0), 2
    ) AS gross_profit_90_days,

    ROUND(
        100.0 * ws.gross_profit_90_days
        / NULLIF(ws.revenue_90_days, 0),
        2
    ) AS gross_profit_margin_pct,

    ROUND(
        1000.0 * COALESCE(ws.gross_profit_90_days, 0)
        / NULLIF(wi.inventory_value, 0),
        2
    ) AS gross_profit_per_1000_inventory_value,

    wi.latest_inventory_date

FROM clean_warehouses w

LEFT JOIN warehouse_inventory wi
    ON w.warehouse_id = wi.warehouse_id

LEFT JOIN warehouse_sales ws
    ON w.warehouse_id = ws.warehouse_id

ORDER BY
    gross_profit_per_1000_inventory_value DESC;
