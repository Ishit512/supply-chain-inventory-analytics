
USE supply_chain_analytics_clean;

WITH date_anomalies AS (

    -- Purchase orders: expected delivery before order date
    SELECT
        'Purchase Orders' AS table_name,
        po_id AS record_id,
        'Expected delivery before order date' AS issue_type,
        order_date_raw,
        expected_delivery_date_raw,
        actual_delivery_date_raw,
        NULL AS ship_date_raw,
        NULL AS delivery_date_raw
    FROM clean_purchase_orders
    WHERE expected_delivery_date < order_date

    UNION ALL

    -- Purchase orders: actual delivery before order date
    SELECT
        'Purchase Orders',
        po_id,
        'Actual delivery before order date',
        order_date_raw,
        expected_delivery_date_raw,
        actual_delivery_date_raw,
        NULL,
        NULL
    FROM clean_purchase_orders
    WHERE actual_delivery_date < order_date

    UNION ALL

    -- Sales orders: shipping before order date
    SELECT
        'Sales Orders',
        order_id,
        'Shipping date before order date',
        order_date_raw,
        NULL,
        NULL,
        ship_date_raw,
        delivery_date_raw
    FROM clean_sales_orders
    WHERE ship_date < order_date

    UNION ALL

    -- Sales orders: delivery before order date
    SELECT
        'Sales Orders',
        order_id,
        'Delivery date before order date',
        order_date_raw,
        NULL,
        NULL,
        ship_date_raw,
        delivery_date_raw
    FROM clean_sales_orders
    WHERE delivery_date < order_date

    UNION ALL

    -- Sales orders: delivery before shipping date
    SELECT
        'Sales Orders',
        order_id,
        'Delivery date before shipping date',
        order_date_raw,
        NULL,
        NULL,
        ship_date_raw,
        delivery_date_raw
    FROM clean_sales_orders
    WHERE delivery_date < ship_date
),

ranked_anomalies AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY table_name, issue_type
            ORDER BY record_id
        ) AS row_num
    FROM date_anomalies
)

SELECT
    table_name,
    record_id,
    issue_type,
    order_date_raw,
    expected_delivery_date_raw,
    actual_delivery_date_raw,
    ship_date_raw,
    delivery_date_raw
FROM ranked_anomalies
WHERE row_num <= 10
ORDER BY table_name, issue_type, record_id;
