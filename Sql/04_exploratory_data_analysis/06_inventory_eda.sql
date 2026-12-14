
USE supply_chain_analytics_clean;

-- Inventory overview and basic metrics

SELECT
    COUNT(*) AS total_inventory_records,
    COUNT(DISTINCT i.product_id) AS unique_products,
    COUNT(DISTINCT i.warehouse_id) AS unique_warehouses,
    SUM(i.stock_on_hand) AS total_stock_units,
    ROUND(AVG(i.stock_on_hand), 2) AS avg_stock_per_record,
    MIN(i.stock_on_hand) AS minimum_stock,
    MAX(i.stock_on_hand) AS maximum_stock,
    ROUND(SUM(i.stock_on_hand * p.unit_cost), 2)
        AS total_inventory_cost
FROM clean_inventory i
LEFT JOIN clean_products p
    ON i.product_id = p.product_id;
    
    


SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT inventory_date) AS distinct_snapshot_dates,
    MIN(inventory_date) AS first_snapshot_date,
    MAX(inventory_date) AS latest_snapshot_date,

    COUNT(DISTINCT product_id) AS distinct_products,
    COUNT(DISTINCT warehouse_id) AS distinct_warehouses,

    SUM(inventory_date IS NULL) AS missing_snapshot_dates,

    SUM(
        CASE
            WHEN inventory_date = (
                SELECT MAX(inventory_date)
                FROM clean_inventory
            )
            THEN 1
            ELSE 0
        END
    ) AS records_on_latest_date

FROM clean_inventory;

-- Check duplicate product/warehouse/date combinations

SELECT
    product_id,
    warehouse_id,
    inventory_date,
    COUNT(*) AS duplicate_count
FROM clean_inventory
GROUP BY
    product_id,
    warehouse_id,
    inventory_date
HAVING COUNT(*) > 1
ORDER BY duplicate_count DESC;



USE supply_chain_analytics_clean;

-- Latest available inventory snapshot

WITH latest_snapshot AS (
    SELECT MAX(inventory_date) AS latest_date
    FROM clean_inventory
)

SELECT
    i.inventory_date,
    COUNT(*) AS inventory_records,
    COUNT(DISTINCT i.product_id) AS unique_products,
    COUNT(DISTINCT i.warehouse_id) AS unique_warehouses,

    SUM(i.stock_on_hand) AS total_stock_units,

    ROUND(
        SUM(i.stock_on_hand * p.unit_cost), 2
    ) AS estimated_inventory_cost,

    COUNT(p.product_id) AS matched_product_records,

    SUM(
        CASE
            WHEN p.product_id IS NULL THEN 1
            ELSE 0
        END
    ) AS unmatched_product_records

FROM clean_inventory i

CROSS JOIN latest_snapshot ls

LEFT JOIN clean_products p
    ON i.product_id = p.product_id

WHERE i.inventory_date = ls.latest_date

GROUP BY i.inventory_date;


USE supply_chain_analytics_clean;

-- Latest inventory distribution by warehouse

WITH latest_snapshot AS (
    SELECT MAX(inventory_date) AS latest_date
    FROM clean_inventory
)

SELECT
    w.warehouse_id,
    w.warehouse_name,

    COUNT(i.inventory_id) AS inventory_records,

    COUNT(DISTINCT i.product_id) AS unique_products,

    SUM(i.stock_on_hand) AS total_stock_units,

    ROUND(
        SUM(i.stock_on_hand * p.unit_cost), 2
    ) AS estimated_inventory_cost,

    SUM(
        CASE
            WHEN p.product_id IS NULL THEN 1
            ELSE 0
        END
    ) AS unmatched_product_records

FROM clean_warehouses w

LEFT JOIN clean_inventory i
    ON w.warehouse_id = i.warehouse_id

    AND i.inventory_date = (
        SELECT latest_date
        FROM latest_snapshot
    )

LEFT JOIN clean_products p
    ON i.product_id = p.product_id

GROUP BY
    w.warehouse_id,
    w.warehouse_name

ORDER BY estimated_inventory_cost DESC;



-- Latest snapshot: classify inventory replenishment status

WITH latest_snapshot AS (
    SELECT MAX(inventory_date) AS latest_date
    FROM clean_inventory
),
inventory_status AS (
    SELECT
        i.warehouse_id,
        w.warehouse_name,
        i.product_id,
        i.stock_on_hand,
        i.reorder_point,
        i.safety_stock,
        CASE
            WHEN i.product_id IS NULL THEN 'MISSING PRODUCT ID'
            WHEN p.product_id IS NULL THEN 'UNMATCHED PRODUCT'
            WHEN i.stock_on_hand < i.safety_stock
                THEN 'CRITICAL - BELOW SAFETY STOCK'
            WHEN i.stock_on_hand <= i.reorder_point
                THEN 'REORDER REQUIRED'
            ELSE 'SUFFICIENT STOCK'
        END AS stock_status
    FROM clean_inventory i
    LEFT JOIN clean_products p
        ON i.product_id = p.product_id
    LEFT JOIN clean_warehouses w
        ON i.warehouse_id = w.warehouse_id
    CROSS JOIN latest_snapshot ls
    WHERE i.inventory_date = ls.latest_date
)
SELECT
    warehouse_id,
    warehouse_name,
    stock_status,
    COUNT(*) AS product_records,
    SUM(stock_on_hand) AS total_stock_units
FROM inventory_status
GROUP BY
    warehouse_id,
    warehouse_name,
    stock_status
ORDER BY
    warehouse_id,
    product_records DESC;
    
    USE supply_chain_analytics_clean;

-- Validate inventory thresholds in the latest snapshot

USE supply_chain_analytics_clean;

-- Validate inventory thresholds in the latest snapshot

SELECT
    COUNT(*) AS total_records,

    SUM(
        CASE WHEN stock_on_hand IS NULL
        THEN 1 ELSE 0 END
    ) AS missing_stock,

    SUM(
        CASE WHEN reorder_point IS NULL
        THEN 1 ELSE 0 END
    ) AS missing_reorder_point,

    SUM(
        CASE WHEN safety_stock IS NULL
        THEN 1 ELSE 0 END
    ) AS missing_safety_stock,

    SUM(
        CASE WHEN reorder_point < safety_stock
        THEN 1 ELSE 0 END
    ) AS reorder_below_safety_stock,

    SUM(
        CASE WHEN reorder_point < 0 OR safety_stock < 0
        THEN 1 ELSE 0 END
    ) AS negative_thresholds

FROM clean_inventory
WHERE inventory_date = (
    SELECT MAX(inventory_date)
    FROM clean_inventory
);


