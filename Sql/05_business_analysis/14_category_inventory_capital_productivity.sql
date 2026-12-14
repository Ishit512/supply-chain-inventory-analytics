
-- ============================================================
-- PROJECT: SUPPLY CHAIN ANALYTICS
-- PHASE 7: BUSINESS ANALYSIS
-- BUSINESS QUESTION 6:
-- WHICH CATEGORIES GENERATE THE STRONGEST PROFIT
-- RELATIVE TO THE CAPITAL INVESTED IN INVENTORY?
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


-- STEP 2: Calculate current inventory value
-- at product level across warehouses.

inventory_by_product AS (
    SELECT
        li.product_id,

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
        li.product_id
),


-- STEP 3: Aggregate inventory investment by category.

category_inventory AS (
    SELECT
        p.category,

        COUNT(DISTINCT p.product_id) AS inventory_products,

        SUM(ip.current_stock_units) AS current_stock_units,

        SUM(ip.inventory_value) AS inventory_value,

        MAX(ip.latest_inventory_date) AS latest_inventory_date

    FROM inventory_by_product ip

    INNER JOIN clean_products p
        ON ip.product_id = p.product_id

    GROUP BY
        p.category
),


-- STEP 4: Identify the latest sales date
-- and define the recent 90-day period.

date_anchor AS (
    SELECT
        MAX(order_date) AS analysis_end_date
    FROM clean_sales_orders
),


-- STEP 5: Calculate recent category profitability.

category_sales AS (
    SELECT
        p.category,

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
        p.category
)


-- STEP 6: Compare recent profitability
-- against current inventory investment.

SELECT
    ci.category,

    ci.inventory_products,

    ci.current_stock_units,

    ROUND(ci.inventory_value, 2) AS inventory_value,

    COALESCE(cs.units_sold_90_days, 0) AS units_sold_90_days,

    ROUND(
        COALESCE(cs.revenue_90_days, 0), 2
    ) AS revenue_90_days,

    ROUND(
        COALESCE(cs.gross_profit_90_days, 0), 2
    ) AS gross_profit_90_days,

    ROUND(
        100.0 * COALESCE(cs.gross_profit_90_days, 0)
        / NULLIF(cs.revenue_90_days, 0),
        2
    ) AS gross_profit_margin_pct,

    ROUND(
        COALESCE(cs.gross_profit_90_days, 0)
        / NULLIF(ci.inventory_value, 0),
        4
    ) AS inventory_capital_productivity,

    ROUND(
        1000.0 * COALESCE(cs.gross_profit_90_days, 0)
        / NULLIF(ci.inventory_value, 0),
        2
    ) AS gross_profit_per_1000_inventory_value,

    ci.latest_inventory_date

FROM category_inventory ci

LEFT JOIN category_sales cs
    ON ci.category = cs.category

ORDER BY
    inventory_capital_productivity DESC;
