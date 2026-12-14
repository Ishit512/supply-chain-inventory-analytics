
-- ============================================================
-- PROJECT: SUPPLY CHAIN ANALYTICS
-- PHASE 7: BUSINESS ANALYSIS
-- BUSINESS QUESTION 8:
-- ARE PRODUCTS POSITIONED IN THE RIGHT WAREHOUSES
-- BASED ON LOCAL DEMAND?
-- DATABASE: supply_chain_analytics_clean
-- MYSQL: 8.0+
-- ============================================================

USE supply_chain_analytics_clean;


-- STEP 1: Get the latest inventory record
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


-- STEP 2: Calculate current inventory
-- and its estimated cost value.

inventory_position AS (
    SELECT
        li.product_id,
        li.warehouse_id,
        li.inventory_date,
        li.stock_on_hand,

        li.stock_on_hand * p.unit_cost AS inventory_value

    FROM latest_inventory li

    INNER JOIN clean_products p
        ON li.product_id = p.product_id

    WHERE li.row_num = 1
),


-- STEP 3: Calculate product sales by warehouse
-- for the latest 90-day period.

date_anchor AS (
    SELECT
        MAX(order_date) AS analysis_end_date
    FROM clean_sales_orders
),

warehouse_product_sales AS (
    SELECT
        s.product_id,
        s.warehouse_id,

        COUNT(DISTINCT s.order_id) AS local_orders_90_days,

        SUM(s.quantity) AS local_units_sold_90_days

    FROM clean_sales_orders s

    CROSS JOIN date_anchor d

    WHERE s.order_date BETWEEN
        DATE_SUB(d.analysis_end_date, INTERVAL 89 DAY)
        AND d.analysis_end_date

    GROUP BY
        s.product_id,
        s.warehouse_id
),


-- STEP 4: Combine inventory and sales
-- at product and warehouse level.

product_warehouse_base AS (
    SELECT
        ip.product_id,
        p.product_name,
        p.category,
        ip.warehouse_id,
        w.warehouse_name,

        ip.inventory_date,
        ip.stock_on_hand,
        ip.inventory_value,

        COALESCE(
            ws.local_orders_90_days, 0
        ) AS local_orders_90_days,

        COALESCE(
            ws.local_units_sold_90_days, 0
        ) AS local_units_sold_90_days

    FROM inventory_position ip

    INNER JOIN clean_products p
        ON ip.product_id = p.product_id

    INNER JOIN clean_warehouses w
        ON ip.warehouse_id = w.warehouse_id

    LEFT JOIN warehouse_product_sales ws
        ON ip.product_id = ws.product_id
        AND ip.warehouse_id = ws.warehouse_id
),


-- STEP 5: Compare each product's local demand
-- with its demand across all warehouses.

product_warehouse_metrics AS (
    SELECT
        *,

        SUM(local_units_sold_90_days) OVER (
            PARTITION BY product_id
        ) AS total_product_sales_90_days,

        SUM(local_units_sold_90_days) OVER (
            PARTITION BY product_id
        ) - local_units_sold_90_days
        AS other_warehouse_sales_90_days,

        ROUND(
            stock_on_hand
            / NULLIF(local_units_sold_90_days / 90.0, 0),
            2
        ) AS local_inventory_cover_days

    FROM product_warehouse_base
)


-- STEP 6: Identify potential allocation review candidates.

SELECT
    product_id,
    product_name,
    category,
    warehouse_id,
    warehouse_name,

    stock_on_hand,
    ROUND(inventory_value, 2) AS inventory_value,

    local_orders_90_days,
    local_units_sold_90_days,

    other_warehouse_sales_90_days,
    total_product_sales_90_days,

    local_inventory_cover_days,

    ROUND(
        100.0 * local_units_sold_90_days
        / NULLIF(total_product_sales_90_days, 0),
        2
    ) AS local_sales_share_pct,

    CASE

        WHEN total_product_sales_90_days = 0
            THEN 'NO RECENT DEMAND ANYWHERE'

        WHEN local_units_sold_90_days = 0
            THEN 'NO LOCAL DEMAND - REVIEW ALLOCATION'

        WHEN local_inventory_cover_days > 90
             AND other_warehouse_sales_90_days
                 > local_units_sold_90_days
            THEN 'HIGH LOCAL COVER - REVIEW ALLOCATION'

        WHEN local_inventory_cover_days > 90
            THEN 'HIGH LOCAL INVENTORY COVER'

        ELSE 'LOCAL DEMAND ACTIVE'

    END AS allocation_status

FROM product_warehouse_metrics

ORDER BY
    CASE
        WHEN total_product_sales_90_days > 0
             AND local_units_sold_90_days = 0 THEN 1

        WHEN local_inventory_cover_days > 90
             AND other_warehouse_sales_90_days
                 > local_units_sold_90_days THEN 2

        WHEN local_inventory_cover_days > 90 THEN 3

        ELSE 4
    END,

    inventory_value DESC;
