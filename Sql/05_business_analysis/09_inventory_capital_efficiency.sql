-- ============================================================
-- PROJECT: SUPPLY CHAIN ANALYTICS
-- PHASE 7: BUSINESS ANALYSIS
-- ANALYSIS 1: INVENTORY CAPITAL EFFICIENCY
-- DATABASE: supply_chain_analytics_clean
-- MYSQL: 8.0+
-- ============================================================

USE supply_chain_analytics_clean;


-- Identify products where inventory investment is high
-- relative to recent customer demand.

WITH date_anchor AS (
    SELECT
        MAX(order_date) AS analysis_end_date
    FROM clean_sales_orders
),

latest_inventory AS (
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

product_inventory AS (
    SELECT
        product_id,
        SUM(stock_on_hand) AS total_stock_units

    FROM latest_inventory
    WHERE rn = 1
    GROUP BY product_id
),

recent_demand AS (
    SELECT
        s.product_id,
        SUM(s.quantity) AS units_sold_90_days

    FROM clean_sales_orders s
    CROSS JOIN date_anchor d

    WHERE s.order_date >= DATE_SUB(
              d.analysis_end_date,
              INTERVAL 89 DAY
          )
      AND s.order_date <= d.analysis_end_date
      AND s.quantity > 0

    GROUP BY s.product_id
),

inventory_efficiency AS (
    SELECT
        p.product_id,
        p.product_name,
        p.category,
        p.unit_cost,

        COALESCE(i.total_stock_units, 0) AS total_stock_units,

        COALESCE(r.units_sold_90_days, 0) AS units_sold_90_days,

        COALESCE(i.total_stock_units, 0) * p.unit_cost
            AS inventory_cost_value,

        COALESCE(r.units_sold_90_days, 0) / 90.0
            AS average_daily_demand,

        COALESCE(i.total_stock_units, 0)
            / NULLIF(
                COALESCE(r.units_sold_90_days, 0) / 90.0,
                0
            ) AS inventory_cover_days

    FROM clean_products p

    LEFT JOIN product_inventory i
        ON p.product_id = i.product_id

    LEFT JOIN recent_demand r
        ON p.product_id = r.product_id

    WHERE p.unit_cost IS NOT NULL
      AND p.unit_cost >= 0
)

SELECT
    product_id,
    product_name,
    category,

    total_stock_units,
    units_sold_90_days,

    ROUND(average_daily_demand, 2) AS average_daily_demand,

    ROUND(inventory_cover_days, 2) AS inventory_cover_days,

    ROUND(inventory_cost_value, 2) AS inventory_cost_value,

    CASE
        WHEN total_stock_units = 0
            THEN 'NO STOCK'

        WHEN units_sold_90_days = 0
            THEN 'NO RECENT DEMAND'

        WHEN inventory_cover_days > 90
            THEN 'VERY HIGH INVENTORY COVER'

        WHEN inventory_cover_days > 60
            THEN 'HIGH INVENTORY COVER'

        WHEN inventory_cover_days > 30
            THEN 'MODERATE INVENTORY COVER'

        ELSE 'HEALTHY INVENTORY COVER'
    END AS inventory_efficiency_status,

    ROUND(
        CASE
            WHEN total_stock_units > 0
             AND (
                    units_sold_90_days = 0
                    OR inventory_cover_days > 90
                 )
            THEN inventory_cost_value
            ELSE 0
        END,
        2
    ) AS potential_capital_exposure

FROM inventory_efficiency

ORDER BY
    potential_capital_exposure DESC,
    inventory_cost_value DESC;
    

-- ============================================================
-- 2. CATEGORY-WISE INVENTORY CAPITAL EXPOSURE
-- Identify categories with the highest inventory investment
-- relative to recent customer demand.
-- ============================================================

WITH date_anchor AS (
    SELECT
        MAX(order_date) AS analysis_end_date
    FROM clean_sales_orders
),

latest_inventory AS (
    SELECT
        product_id,
        warehouse_id,
        stock_on_hand,

        ROW_NUMBER() OVER (
            PARTITION BY product_id, warehouse_id
            ORDER BY inventory_date DESC, inventory_id DESC
        ) AS rn

    FROM clean_inventory
    WHERE inventory_date IS NOT NULL
),

product_inventory AS (
    SELECT
        product_id,
        SUM(stock_on_hand) AS total_stock_units

    FROM latest_inventory
    WHERE rn = 1
    GROUP BY product_id
),

recent_demand AS (
    SELECT
        s.product_id,
        SUM(s.quantity) AS units_sold_90_days

    FROM clean_sales_orders s
    CROSS JOIN date_anchor d

    WHERE s.order_date >= DATE_SUB(
              d.analysis_end_date,
              INTERVAL 89 DAY
          )
      AND s.order_date <= d.analysis_end_date
      AND s.quantity > 0

    GROUP BY s.product_id
),

product_metrics AS (
    SELECT
        p.product_id,
        p.category,

        COALESCE(i.total_stock_units, 0) AS stock_units,

        COALESCE(r.units_sold_90_days, 0) AS units_sold_90_days,

        COALESCE(i.total_stock_units, 0) * p.unit_cost
            AS inventory_cost_value,

        COALESCE(i.total_stock_units, 0)
        / NULLIF(
            COALESCE(r.units_sold_90_days, 0) / 90.0,
            0
        ) AS inventory_cover_days

    FROM clean_products p

    LEFT JOIN product_inventory i
        ON p.product_id = i.product_id

    LEFT JOIN recent_demand r
        ON p.product_id = r.product_id

    WHERE p.unit_cost IS NOT NULL
      AND p.unit_cost >= 0
),

category_analysis AS (
    SELECT
        category,

        COUNT(*) AS total_products,

        SUM(stock_units) AS total_stock_units,

        SUM(inventory_cost_value) AS total_inventory_value,

        SUM(
            CASE
                WHEN units_sold_90_days = 0
                THEN 1 ELSE 0
            END
        ) AS products_with_no_recent_demand,

        SUM(
            CASE
                WHEN inventory_cover_days > 90
                THEN 1 ELSE 0
            END
        ) AS products_with_high_inventory_cover,

        SUM(
            CASE
                WHEN units_sold_90_days = 0
                  OR inventory_cover_days > 90
                THEN inventory_cost_value
                ELSE 0
            END
        ) AS potential_capital_exposure

    FROM product_metrics
    GROUP BY category
)

SELECT
    category,

    total_products,

    total_stock_units,

    ROUND(total_inventory_value, 2) AS total_inventory_value,

    products_with_no_recent_demand,

    products_with_high_inventory_cover,

    ROUND(potential_capital_exposure, 2)
        AS potential_capital_exposure,

    ROUND(
        100.0 * potential_capital_exposure
        / NULLIF(total_inventory_value, 0),
        2
    ) AS exposure_pct_of_category_inventory,

    ROUND(
        100.0 * potential_capital_exposure
        / NULLIF(
            SUM(potential_capital_exposure) OVER (),
            0
        ),
        2
    ) AS contribution_to_total_exposure_pct

FROM category_analysis

ORDER BY potential_capital_exposure DESC;

-- ============================================================
-- 3. SALES WINDOW AND INVENTORY DATE VALIDATION
-- Verify whether the 90-day demand period is representative.
-- ============================================================

WITH date_anchor AS (
    SELECT
        MAX(order_date) AS analysis_end_date
    FROM clean_sales_orders
)

SELECT
    MIN(s.order_date) AS first_sales_date,

    MAX(s.order_date) AS latest_sales_date,

    d.analysis_end_date,

    DATE_SUB(
        d.analysis_end_date,
        INTERVAL 89 DAY
    ) AS analysis_window_start,

    COUNT(
        CASE
            WHEN s.order_date >= DATE_SUB(
                d.analysis_end_date,
                INTERVAL 89 DAY
            )
            THEN 1
        END
    ) AS orders_in_90_day_window,

    SUM(
        CASE
            WHEN s.order_date >= DATE_SUB(
                d.analysis_end_date,
                INTERVAL 89 DAY
            )
            THEN s.quantity
            ELSE 0
        END
    ) AS units_sold_in_90_day_window,

    COUNT(*) AS total_sales_records

FROM clean_sales_orders s
CROSS JOIN date_anchor d

GROUP BY d.analysis_end_date;


-- Check latest available inventory date

SELECT
    MIN(inventory_date) AS first_inventory_date,
    MAX(inventory_date) AS latest_inventory_date,
    COUNT(*) AS inventory_records
FROM clean_inventory;

-- ============================================================
-- 4. MULTI-PERIOD DEMAND AND INVENTORY COVER ANALYSIS
-- Compare recent demand with annual demand.
-- Identify products with consistently high inventory exposure.
-- ============================================================

WITH date_anchor AS (
    SELECT
        MAX(order_date) AS analysis_end_date
    FROM clean_sales_orders
),

latest_inventory AS (
    SELECT
        product_id,
        warehouse_id,
        stock_on_hand,

        ROW_NUMBER() OVER (
            PARTITION BY product_id, warehouse_id
            ORDER BY inventory_date DESC, inventory_id DESC
        ) AS rn

    FROM clean_inventory
    WHERE inventory_date IS NOT NULL
),

product_inventory AS (
    SELECT
        product_id,
        SUM(stock_on_hand) AS total_stock_units

    FROM latest_inventory
    WHERE rn = 1
    GROUP BY product_id
),

demand_analysis AS (
    SELECT
        s.product_id,

        SUM(
            CASE
                WHEN s.order_date >= DATE_SUB(
                    d.analysis_end_date, INTERVAL 89 DAY
                )
                THEN s.quantity ELSE 0
            END
        ) AS units_sold_90_days,

        SUM(
            CASE
                WHEN s.order_date >= DATE_SUB(
                    d.analysis_end_date, INTERVAL 179 DAY
                )
                THEN s.quantity ELSE 0
            END
        ) AS units_sold_180_days,

        SUM(
            CASE
                WHEN s.order_date >= DATE_SUB(
                    d.analysis_end_date, INTERVAL 364 DAY
                )
                THEN s.quantity ELSE 0
            END
        ) AS units_sold_365_days

    FROM clean_sales_orders s
    CROSS JOIN date_anchor d

    WHERE s.order_date >= DATE_SUB(
        d.analysis_end_date, INTERVAL 364 DAY
    )

    GROUP BY s.product_id
),

product_metrics AS (
    SELECT
        p.product_id,
        p.product_name,
        p.category,

        COALESCE(i.total_stock_units, 0) AS total_stock_units,

        COALESCE(d.units_sold_90_days, 0) AS units_sold_90_days,

        COALESCE(d.units_sold_180_days, 0) AS units_sold_180_days,

        COALESCE(d.units_sold_365_days, 0) AS units_sold_365_days,

        COALESCE(i.total_stock_units, 0) * p.unit_cost
            AS inventory_cost_value,

        COALESCE(d.units_sold_365_days, 0) / 365.0
            AS average_daily_demand_365_days,

        COALESCE(d.units_sold_90_days, 0) / 90.0
            AS average_daily_demand_90_days

    FROM clean_products p

    LEFT JOIN product_inventory i
        ON p.product_id = i.product_id

    LEFT JOIN demand_analysis d
        ON p.product_id = d.product_id

    WHERE p.unit_cost IS NOT NULL
      AND p.unit_cost >= 0
)

SELECT
    product_id,
    product_name,
    category,

    total_stock_units,

    units_sold_90_days,
    units_sold_180_days,
    units_sold_365_days,

    ROUND(average_daily_demand_90_days, 2)
        AS average_daily_demand_90_days,

    ROUND(average_daily_demand_365_days, 2)
        AS average_daily_demand_365_days,

    ROUND(
        total_stock_units
        / NULLIF(average_daily_demand_365_days, 0),
        2
    ) AS inventory_cover_days_365,

    ROUND(inventory_cost_value, 2)
        AS inventory_cost_value,

    CASE
        WHEN total_stock_units = 0
            THEN 'NO STOCK'

        WHEN units_sold_365_days = 0
            THEN 'NO ANNUAL DEMAND'

        WHEN units_sold_90_days = 0
            THEN 'NO RECENT DEMAND'

        WHEN average_daily_demand_90_days
             < average_daily_demand_365_days * 0.50
            THEN 'DECLINING DEMAND'

        WHEN average_daily_demand_90_days
             > average_daily_demand_365_days * 1.50
            THEN 'INCREASING DEMAND'

        WHEN total_stock_units
             / NULLIF(average_daily_demand_365_days, 0) > 90
            THEN 'HIGH INVENTORY COVER'

        ELSE 'BALANCED'
    END AS inventory_demand_status

FROM product_metrics

ORDER BY
    inventory_cost_value DESC;
    
    -- ============================================================
-- 5. PRODUCT-LEVEL DEMAND DECLINE AND CAPITAL RISK
-- Compare the latest 90 days with the previous 90 days.
-- Identify products with falling demand and high inventory.
-- ============================================================

WITH date_anchor AS (
    SELECT
        MAX(order_date) AS analysis_end_date
    FROM clean_sales_orders
),

latest_inventory AS (
    SELECT
        product_id,
        warehouse_id,
        stock_on_hand,

        ROW_NUMBER() OVER (
            PARTITION BY product_id, warehouse_id
            ORDER BY inventory_date DESC, inventory_id DESC
        ) AS rn

    FROM clean_inventory
    WHERE inventory_date IS NOT NULL
),

product_inventory AS (
    SELECT
        product_id,
        SUM(stock_on_hand) AS total_stock_units

    FROM latest_inventory
    WHERE rn = 1
    GROUP BY product_id
),

sales_periods AS (
    SELECT
        s.product_id,

        SUM(
            CASE
                WHEN s.order_date >= DATE_SUB(
                    d.analysis_end_date, INTERVAL 89 DAY
                )
                THEN s.quantity
                ELSE 0
            END
        ) AS current_90_day_sales,

        SUM(
            CASE
                WHEN s.order_date >= DATE_SUB(
                    d.analysis_end_date, INTERVAL 179 DAY
                )
                 AND s.order_date < DATE_SUB(
                    d.analysis_end_date, INTERVAL 89 DAY
                )
                THEN s.quantity
                ELSE 0
            END
        ) AS previous_90_day_sales

    FROM clean_sales_orders s
    CROSS JOIN date_anchor d

    WHERE s.order_date >= DATE_SUB(
        d.analysis_end_date, INTERVAL 179 DAY
    )

    GROUP BY s.product_id
),

product_risk AS (
    SELECT
        p.product_id,
        p.product_name,
        p.category,

        COALESCE(i.total_stock_units, 0) AS total_stock_units,

        COALESCE(sp.current_90_day_sales, 0)
            AS current_90_day_sales,

        COALESCE(sp.previous_90_day_sales, 0)
            AS previous_90_day_sales,

        COALESCE(i.total_stock_units, 0) * p.unit_cost
            AS inventory_cost_value,

        ROUND(
            100.0 * (
                COALESCE(sp.current_90_day_sales, 0)
                - COALESCE(sp.previous_90_day_sales, 0)
            ) / NULLIF(sp.previous_90_day_sales, 0),
            2
        ) AS demand_change_pct

    FROM clean_products p

    LEFT JOIN product_inventory i
        ON p.product_id = i.product_id

    LEFT JOIN sales_periods sp
        ON p.product_id = sp.product_id

    WHERE p.unit_cost IS NOT NULL
      AND p.unit_cost >= 0
)

SELECT
    product_id,
    product_name,
    category,

    total_stock_units,

    current_90_day_sales,
    previous_90_day_sales,

    demand_change_pct,

    ROUND(inventory_cost_value, 2)
        AS inventory_cost_value,

    CASE
        WHEN current_90_day_sales = 0
         AND previous_90_day_sales = 0
            THEN 'NO SALES IN BOTH PERIODS'

        WHEN current_90_day_sales = 0
            THEN 'NO CURRENT DEMAND'

        WHEN previous_90_day_sales = 0
            THEN 'NEW OR RECOVERING DEMAND'

        WHEN demand_change_pct <= -50
            THEN 'SEVERE DEMAND DECLINE'

        WHEN demand_change_pct < 0
            THEN 'MODERATE DEMAND DECLINE'

        WHEN demand_change_pct >= 50
            THEN 'STRONG DEMAND GROWTH'

        ELSE 'STABLE OR MODERATE GROWTH'
    END AS demand_trend_status,

    CASE
        WHEN current_90_day_sales = 0
         AND total_stock_units > 0
            THEN 'HIGH PRIORITY REVIEW'

        WHEN demand_change_pct <= -50
         AND total_stock_units > 0
            THEN 'HIGH PRIORITY REVIEW'

        WHEN demand_change_pct < 0
         AND total_stock_units > 0
            THEN 'MONITOR INVENTORY'

        ELSE 'NORMAL REVIEW'
    END AS inventory_action_priority

FROM product_risk

ORDER BY
    CASE inventory_action_priority
        WHEN 'HIGH PRIORITY REVIEW' THEN 1
        WHEN 'MONITOR INVENTORY' THEN 2
        ELSE 3
    END,
    inventory_cost_value DESC;