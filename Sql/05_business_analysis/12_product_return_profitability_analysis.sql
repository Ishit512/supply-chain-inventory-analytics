
-- ============================================================
-- PROJECT: SUPPLY CHAIN ANALYTICS
-- PHASE 7: BUSINESS ANALYSIS
-- BUSINESS QUESTION 4:
-- ARE PRODUCT RETURNS REDUCING PROFITABILITY?
-- DATABASE: supply_chain_analytics_clean
-- MYSQL: 8.0+
-- ============================================================

USE supply_chain_analytics_clean;


-- 1. Aggregate sales at order and product level

WITH sales_by_order_product AS (
    SELECT
        order_id,
        product_id,
        SUM(quantity) AS sold_units
    FROM clean_sales_orders
    GROUP BY
        order_id,
        product_id
),


-- 2. Aggregate returns at the same level

returns_by_order_product AS (
    SELECT
        order_id,
        product_id,
        SUM(quantity) AS returned_units,
        COUNT(*) AS return_records
    FROM clean_returns
    GROUP BY
        order_id,
        product_id
),


-- 3. Match returns with their original sales

matched_returns AS (
    SELECT
        r.order_id,
        r.product_id,
        s.sold_units,
        r.returned_units,
        r.return_records
    FROM returns_by_order_product r
    INNER JOIN sales_by_order_product s
        ON r.order_id = s.order_id
        AND r.product_id = s.product_id
),


-- 4. Calculate total sales for each product

product_sales AS (
    SELECT
        product_id,
        SUM(sold_units) AS total_sold_units
    FROM sales_by_order_product
    GROUP BY product_id
),


-- 5. Calculate matched return metrics by product

product_returns AS (
    SELECT
        product_id,
        SUM(returned_units) AS matched_returned_units,
        SUM(return_records) AS matched_return_records,
        COUNT(*) AS returned_order_product_combinations
    FROM matched_returns
    GROUP BY product_id
),


-- 6. Identify returns that cannot be matched to sales

unmatched_returns AS (
    SELECT
        r.product_id,
        SUM(r.returned_units) AS unmatched_returned_units,
        SUM(r.return_records) AS unmatched_return_records
    FROM returns_by_order_product r
    LEFT JOIN sales_by_order_product s
        ON r.order_id = s.order_id
        AND r.product_id = s.product_id
    WHERE s.order_id IS NULL
    GROUP BY r.product_id
)


-- 7. Final product-level return and profitability analysis

SELECT
    p.product_id,
    p.product_name,
    p.category,

    COALESCE(ps.total_sold_units, 0) AS total_sold_units,

    COALESCE(pr.matched_returned_units, 0)
        AS matched_returned_units,

    COALESCE(pr.matched_return_records, 0)
        AS matched_return_records,

    ROUND(
        100.0 * COALESCE(pr.matched_returned_units, 0)
        / NULLIF(ps.total_sold_units, 0),
        2
    ) AS return_rate_pct,

    ROUND(
        COALESCE(pr.matched_returned_units, 0)
        * p.unit_price,
        2
    ) AS estimated_returned_sales_value,

    ROUND(
        COALESCE(pr.matched_returned_units, 0)
        * (p.unit_price - p.unit_cost),
        2
    ) AS gross_profit_associated_with_returned_units,

    COALESCE(ur.unmatched_returned_units, 0)
        AS unmatched_returned_units,

    COALESCE(ur.unmatched_return_records, 0)
        AS unmatched_return_records

FROM clean_products p

LEFT JOIN product_sales ps
    ON p.product_id = ps.product_id

LEFT JOIN product_returns pr
    ON p.product_id = pr.product_id

LEFT JOIN unmatched_returns ur
    ON p.product_id = ur.product_id

WHERE
    COALESCE(pr.matched_returned_units, 0) > 0
    OR COALESCE(ur.unmatched_returned_units, 0) > 0

ORDER BY
    gross_profit_associated_with_returned_units DESC;
