
USE supply_chain_analytics_clean;

-- Business Question:
-- Are high-profit products supported by sufficient inventory?

WITH latest_inventory AS
(
    SELECT
        product_id,
        warehouse_id,
        stock_on_hand

    FROM
    (
        SELECT
            product_id,
            warehouse_id,
            stock_on_hand,

            ROW_NUMBER() OVER (
                PARTITION BY product_id, warehouse_id
                ORDER BY inventory_date DESC
            ) AS rn

        FROM clean_inventory
        WHERE inventory_date IS NOT NULL
    ) ranked_inventory

    WHERE rn = 1
),

inventory_by_product AS
(
    SELECT
        product_id,
        SUM(stock_on_hand) AS current_stock_units
    FROM latest_inventory
    GROUP BY product_id
),

sales_by_product AS
(
    SELECT
        product_id,
        SUM(quantity) AS units_sold,
        ROUND(
            SUM(quantity * unit_price), 2
        ) AS estimated_revenue,
        ROUND(
            SUM(quantity * (unit_price - unit_cost)), 2
        ) AS estimated_gross_profit

    FROM clean_sales_orders s
    INNER JOIN clean_products p
        USING (product_id)

    GROUP BY product_id
)

SELECT
    p.product_id,
    p.product_name,
    p.category,

    COALESCE(s.units_sold, 0) AS units_sold,

    COALESCE(i.current_stock_units, 0)
        AS current_stock_units,

    COALESCE(s.estimated_revenue, 0)
        AS estimated_revenue,

    COALESCE(s.estimated_gross_profit, 0)
        AS estimated_gross_profit,

    ROUND(
        100.0 * s.estimated_gross_profit
        / NULLIF(s.estimated_revenue, 0), 2
    ) AS gross_profit_margin_pct,

    CASE
        WHEN COALESCE(s.units_sold, 0) = 0
            THEN 'NO SALES'
        WHEN COALESCE(i.current_stock_units, 0) = 0
            THEN 'NO CURRENT STOCK'
        WHEN i.current_stock_units < s.units_sold
            THEN 'STOCK BELOW HISTORICAL SALES'
        ELSE 'STOCK ABOVE HISTORICAL SALES'
    END AS inventory_profitability_status

FROM clean_products p

LEFT JOIN sales_by_product s
    ON p.product_id = s.product_id

LEFT JOIN inventory_by_product i
    ON p.product_id = i.product_id

ORDER BY
    estimated_gross_profit DESC;
    
    
USE supply_chain_analytics_clean;

-- Business Question:
-- Which products generate the highest recent gross profit,
-- and how much inventory do we hold against recent demand?

WITH date_anchor AS
(
    SELECT MAX(order_date) AS analysis_date
    FROM clean_sales_orders
),

latest_inventory AS
(
    SELECT
        product_id,
        warehouse_id,
        stock_on_hand
    FROM
    (
        SELECT
            product_id,
            warehouse_id,
            stock_on_hand,

            ROW_NUMBER() OVER (
                PARTITION BY product_id, warehouse_id
                ORDER BY inventory_date DESC
            ) AS rn

        FROM clean_inventory
        WHERE inventory_date IS NOT NULL
    ) ranked
    WHERE rn = 1
),

inventory_summary AS
(
    SELECT
        product_id,
        SUM(stock_on_hand) AS current_stock_units
    FROM latest_inventory
    GROUP BY product_id
),

recent_sales AS
(
    SELECT
        s.product_id,
        SUM(s.quantity) AS units_sold_90_days,

        ROUND(
            SUM(s.quantity * p.unit_price), 2
        ) AS revenue_90_days,

        ROUND(
            SUM(s.quantity * (p.unit_price - p.unit_cost)), 2
        ) AS gross_profit_90_days

    FROM clean_sales_orders s

    INNER JOIN clean_products p
        ON s.product_id = p.product_id

    CROSS JOIN date_anchor d

    WHERE s.order_date >= DATE_SUB(d.analysis_date, INTERVAL 89 DAY)
      AND s.order_date <= d.analysis_date

    GROUP BY s.product_id
)

SELECT
    p.product_id,
    p.product_name,
    p.category,

    COALESCE(rs.units_sold_90_days, 0)
        AS units_sold_90_days,

    COALESCE(i.current_stock_units, 0)
        AS current_stock_units,

    COALESCE(rs.revenue_90_days, 0)
        AS revenue_90_days,

    COALESCE(rs.gross_profit_90_days, 0)
        AS gross_profit_90_days,

    ROUND(
        100.0 * rs.gross_profit_90_days
        / NULLIF(rs.revenue_90_days, 0), 2
    ) AS gross_profit_margin_pct,

    ROUND(
        COALESCE(i.current_stock_units, 0)
        / NULLIF(rs.units_sold_90_days / 90.0, 0), 2
    ) AS inventory_cover_days,

    CASE
        WHEN p.unit_cost < 0 OR p.unit_price < 0
            THEN 'INVALID PRODUCT PRICING'

        WHEN p.unit_cost > p.unit_price
            THEN 'NEGATIVE UNIT MARGIN'

        WHEN COALESCE(rs.units_sold_90_days, 0) = 0
            THEN 'NO RECENT DEMAND'

        WHEN COALESCE(i.current_stock_units, 0) = 0
            THEN 'NO CURRENT STOCK'

        WHEN i.current_stock_units /
             NULLIF(rs.units_sold_90_days / 90.0, 0) > 90
            THEN 'HIGH INVENTORY COVER'

        ELSE 'REVIEW NORMAL'
    END AS inventory_profitability_status

FROM clean_products p

LEFT JOIN recent_sales rs
    ON p.product_id = rs.product_id

LEFT JOIN inventory_summary i
    ON p.product_id = i.product_id

ORDER BY
    gross_profit_90_days DESC;

