
-- ============================================================
-- PROJECT: SUPPLY CHAIN ANALYTICS
-- PHASE 7: BUSINESS ANALYSIS
-- BUSINESS QUESTION 5:
-- WHICH CATEGORIES GENERATE THE MOST GROSS PROFIT?
-- DATABASE: supply_chain_analytics_clean
-- MYSQL: 8.0+
-- ============================================================

USE supply_chain_analytics_clean;


WITH category_profit AS (
    SELECT
        p.category,

        COUNT(DISTINCT p.product_id) AS total_products,

        SUM(s.quantity) AS total_units_sold,

        SUM(s.quantity * p.unit_price) AS total_revenue,

        SUM(
            s.quantity * (p.unit_price - p.unit_cost)
        ) AS total_gross_profit

    FROM clean_sales_orders s

    INNER JOIN clean_products p
        ON s.product_id = p.product_id

    GROUP BY
        p.category
),

category_metrics AS (
    SELECT
        category,
        total_products,
        total_units_sold,
        total_revenue,
        total_gross_profit,

        ROUND(
            100.0 * total_gross_profit
            / NULLIF(total_revenue, 0),
            2
        ) AS gross_profit_margin_pct,

        ROUND(
            100.0 * total_gross_profit
            / NULLIF(SUM(total_gross_profit) OVER (), 0),
            2
        ) AS gross_profit_contribution_pct,

        DENSE_RANK() OVER (
            ORDER BY total_gross_profit DESC
        ) AS profit_rank

    FROM category_profit
)

SELECT *
FROM category_metrics
ORDER BY total_gross_profit DESC;
