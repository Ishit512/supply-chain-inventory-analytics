
-- ============================================================
-- PROJECT: SUPPLY CHAIN & INVENTORY ANALYTICS
-- BUSINESS QUESTION 9:
-- PURCHASE PLANNING & REPLENISHMENT EFFICIENCY
--
-- Objective:
-- Identify replenishment requirements by product and warehouse,
-- evaluate recent demand, and assess outstanding PO coverage.
--
-- Important:
-- Inventory dates are not synchronized across all products.
-- PO balances are not automatically treated as confirmed supply.
-- ============================================================

USE supply_chain_analytics_clean;

WITH
-- ------------------------------------------------------------
-- 1. Establish the analysis date from available sales data
-- ------------------------------------------------------------

analysis_period AS (
    SELECT
        MAX(order_date) AS analysis_end_date
    FROM clean_sales_orders
),

-- ------------------------------------------------------------
-- 2. Get the latest available inventory record for each
--    product and warehouse
-- ------------------------------------------------------------

inventory_ranked AS (
    SELECT
        product_id,
        warehouse_id,
        inventory_date,
        stock_on_hand,
        reorder_point,
        safety_stock,

        ROW_NUMBER() OVER (
            PARTITION BY product_id, warehouse_id
            ORDER BY inventory_date DESC
        ) AS rn

    FROM clean_inventory
),

latest_inventory AS (
    SELECT
        product_id,
        warehouse_id,
        inventory_date,
        stock_on_hand,
        reorder_point,
        safety_stock
    FROM inventory_ranked
    WHERE rn = 1
),

-- ------------------------------------------------------------
-- 3. Calculate demand during the latest 90 days
-- ------------------------------------------------------------

recent_demand AS (
    SELECT
        s.product_id,
        s.warehouse_id,

        SUM(s.quantity) AS units_sold_90_days,

        COUNT(DISTINCT s.order_id)
            AS sales_orders_90_days

    FROM clean_sales_orders s
    CROSS JOIN analysis_period ap

    WHERE s.order_date BETWEEN
        DATE_SUB(ap.analysis_end_date, INTERVAL 89 DAY)
        AND ap.analysis_end_date

    GROUP BY
        s.product_id,
        s.warehouse_id
),

-- ------------------------------------------------------------
-- 4. Validate raw received quantities and calculate
--    remaining PO quantities
-- ------------------------------------------------------------

purchase_orders AS (
    SELECT
        po_id,
        product_id,
        warehouse_id,
        quantity_ordered,
        expected_delivery_date,
        actual_delivery_date,

        CASE
            WHEN TRIM(quantity_received_raw)
                 REGEXP '^[0-9]+([.]0+)?$'
            THEN CAST(quantity_received_raw AS UNSIGNED)
            ELSE NULL
        END AS received_quantity

    FROM clean_purchase_orders
),

po_balances AS (
    SELECT
        *,

        CASE
            WHEN received_quantity IS NOT NULL
            THEN GREATEST(
                quantity_ordered - received_quantity,
                0
            )
            ELSE NULL
        END AS unreceived_units

    FROM purchase_orders
),

-- ------------------------------------------------------------
-- 5. Summarize outstanding PO quantities by product
--    and warehouse without assuming they are confirmed supply
-- ------------------------------------------------------------

po_summary AS (
    SELECT
        pb.product_id,
        pb.warehouse_id,

        COUNT(*) AS po_records,

        SUM(
            CASE
                WHEN unreceived_units IS NOT NULL
                THEN unreceived_units
                ELSE 0
            END
        ) AS validated_unreceived_units,

        SUM(
            CASE
                WHEN unreceived_units > 0
                 AND actual_delivery_date IS NULL
                 AND expected_delivery_date >= ap.analysis_end_date
                THEN unreceived_units
                ELSE 0
            END
        ) AS potential_future_po_units,

        SUM(
            CASE
                WHEN unreceived_units > 0
                 AND actual_delivery_date IS NULL
                 AND (
                     expected_delivery_date < ap.analysis_end_date
                     OR expected_delivery_date IS NULL
                 )
                THEN unreceived_units
                ELSE 0
            END
        ) AS overdue_or_undated_po_units,

        SUM(
            CASE
                WHEN unreceived_units > 0
                 AND actual_delivery_date IS NOT NULL
                THEN unreceived_units
                ELSE 0
            END
        ) AS delivered_but_incomplete_units,

        SUM(
            CASE
                WHEN received_quantity IS NULL
                THEN 1
                ELSE 0
            END
        ) AS unverified_po_records

    FROM po_balances pb
    CROSS JOIN analysis_period ap

    GROUP BY
        pb.product_id,
        pb.warehouse_id
),

-- ------------------------------------------------------------
-- 6. Combine inventory, demand, products and PO information
-- ------------------------------------------------------------

replenishment_base AS (
    SELECT
        i.product_id,
        p.product_name,
        p.category,
        i.warehouse_id,

        i.inventory_date,

        DATEDIFF(
            ap.analysis_end_date,
            i.inventory_date
        ) AS inventory_age_days,

        i.stock_on_hand,
        i.reorder_point,
        i.safety_stock,

        COALESCE(d.units_sold_90_days, 0)
            AS units_sold_90_days,

        COALESCE(d.sales_orders_90_days, 0)
            AS sales_orders_90_days,

        ROUND(
            COALESCE(d.units_sold_90_days, 0) / 90,
            2
        ) AS average_daily_demand,

        ROUND(
            i.stock_on_hand /
            NULLIF(d.units_sold_90_days / 90, 0),
            1
        ) AS estimated_days_of_stock,

        GREATEST(
            i.reorder_point - i.stock_on_hand,
            0
        ) AS gross_replenishment_gap,

        COALESCE(po.po_records, 0)
            AS po_records,

        COALESCE(po.validated_unreceived_units, 0)
            AS validated_unreceived_units,

        COALESCE(po.potential_future_po_units, 0)
            AS potential_future_po_units,

        COALESCE(po.overdue_or_undated_po_units, 0)
            AS overdue_or_undated_po_units,

        COALESCE(po.delivered_but_incomplete_units, 0)
            AS delivered_but_incomplete_units,

        COALESCE(po.unverified_po_records, 0)
            AS unverified_po_records

    FROM latest_inventory i

    CROSS JOIN analysis_period ap

    LEFT JOIN clean_products p
        ON i.product_id = p.product_id

    LEFT JOIN recent_demand d
        ON i.product_id = d.product_id
       AND i.warehouse_id = d.warehouse_id

    LEFT JOIN po_summary po
        ON i.product_id = po.product_id
       AND i.warehouse_id = po.warehouse_id
)

-- ------------------------------------------------------------
-- 7. Final business output
-- ------------------------------------------------------------

SELECT
    product_id,
    product_name,
    category,
    warehouse_id,

    inventory_date,
    inventory_age_days,

    stock_on_hand,
    reorder_point,
    safety_stock,

    units_sold_90_days,
    sales_orders_90_days,
    average_daily_demand,
    estimated_days_of_stock,

    gross_replenishment_gap,

    potential_future_po_units,
    overdue_or_undated_po_units,
    delivered_but_incomplete_units,
    unverified_po_records,

    CASE
        WHEN inventory_age_days > 30
            THEN 'STALE INVENTORY - VERIFY FIRST'

        WHEN units_sold_90_days = 0
            THEN 'REVIEW - NO RECENT DEMAND'

        WHEN estimated_days_of_stock <= 15
            THEN 'URGENT REPLENISHMENT REVIEW'

        WHEN estimated_days_of_stock <= 30
            THEN 'HIGH PRIORITY'

        ELSE 'REPLENISHMENT REQUIRED'
    END AS replenishment_priority,

    CASE
        WHEN potential_future_po_units >= gross_replenishment_gap
            AND gross_replenishment_gap > 0
            THEN 'POTENTIAL PO COVERAGE - UNCONFIRMED'

        WHEN potential_future_po_units > 0
            THEN 'PARTIAL POTENTIAL PO COVERAGE - UNCONFIRMED'

        WHEN delivered_but_incomplete_units > 0
            THEN 'PO RECONCILIATION REQUIRED'

        WHEN overdue_or_undated_po_units > 0
            THEN 'OVERDUE OR UNDATED PO REVIEW'

        ELSE 'NO POTENTIAL FUTURE PO IDENTIFIED'
    END AS po_coverage_assessment

FROM replenishment_base

WHERE gross_replenishment_gap > 0

ORDER BY
    CASE
        WHEN inventory_age_days > 30 THEN 1
        WHEN units_sold_90_days = 0 THEN 2
        WHEN estimated_days_of_stock <= 15 THEN 3
        WHEN estimated_days_of_stock <= 30 THEN 4
        ELSE 5
    END,

    gross_replenishment_gap DESC;
