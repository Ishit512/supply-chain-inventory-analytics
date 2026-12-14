
USE supply_chain_analytics;

-- Check inventory to products
SELECT COUNT(*) AS orphan_records
FROM stg_inventory c
WHERE c.product_id IS NOT NULL
AND TRIM(c.product_id) <> ''
AND NOT EXISTS (
    SELECT 1
    FROM stg_products p
    WHERE p.product_id = c.product_id
);

-- Check inventory to warehouses
SELECT COUNT(*) AS orphan_records
FROM stg_inventory c
WHERE c.warehouse_id IS NOT NULL
AND TRIM(c.warehouse_id) <> ''
AND NOT EXISTS (
    SELECT 1
    FROM stg_warehouses w
    WHERE w.warehouse_id = c.warehouse_id
);

-- Check products to suppliers
SELECT COUNT(*) AS orphan_records
FROM stg_products c
WHERE c.supplier_id IS NOT NULL
AND TRIM(c.supplier_id) <> ''
AND NOT EXISTS (
    SELECT 1
    FROM stg_suppliers s
    WHERE s.supplier_id = c.supplier_id
);

-- Check purchase orders to products
SELECT COUNT(*) AS orphan_records
FROM stg_purchase_orders c
WHERE c.product_id IS NOT NULL
AND TRIM(c.product_id) <> ''
AND NOT EXISTS (
    SELECT 1
    FROM stg_products p
    WHERE p.product_id = c.product_id
);

-- Check purchase orders to suppliers
SELECT COUNT(*) AS orphan_records
FROM stg_purchase_orders c
WHERE c.supplier_id IS NOT NULL
AND TRIM(c.supplier_id) <> ''
AND NOT EXISTS (
    SELECT 1
    FROM stg_suppliers s
    WHERE s.supplier_id = c.supplier_id
);

-- Check purchase orders to warehouses
SELECT COUNT(*) AS orphan_records
FROM stg_purchase_orders c
WHERE c.warehouse_id IS NOT NULL
AND TRIM(c.warehouse_id) <> ''
AND NOT EXISTS (
    SELECT 1
    FROM stg_warehouses w
    WHERE w.warehouse_id = c.warehouse_id
);

-- Check sales orders to products
SELECT COUNT(*) AS orphan_records
FROM stg_sales_orders c
WHERE c.product_id IS NOT NULL
AND TRIM(c.product_id) <> ''
AND NOT EXISTS (
    SELECT 1
    FROM stg_products p
    WHERE p.product_id = c.product_id
);

-- Check sales orders to warehouses
SELECT COUNT(*) AS orphan_records
FROM stg_sales_orders c
WHERE c.warehouse_id IS NOT NULL
AND TRIM(c.warehouse_id) <> ''
AND NOT EXISTS (
    SELECT 1
    FROM stg_warehouses w
    WHERE w.warehouse_id = c.warehouse_id
);

-- Check returns to products
SELECT COUNT(*) AS orphan_records
FROM stg_returns c
WHERE c.product_id IS NOT NULL
AND TRIM(c.product_id) <> ''
AND NOT EXISTS (
    SELECT 1
    FROM stg_products p
    WHERE p.product_id = c.product_id
);

-- Check returns to sales orders
SELECT COUNT(*) AS orphan_records
FROM stg_returns c
WHERE c.order_id IS NOT NULL
AND TRIM(c.order_id) <> ''
AND NOT EXISTS (
    SELECT 1
    FROM stg_sales_orders s
    WHERE s.order_id = c.order_id
);




-- Step 2.1: Investigate Inventory to Products

-- Identify whether orphan records are caused by
-- whitespace inconsistencies or genuinely missing products.

SELECT
    COUNT(*) AS total_flagged_orphans,

    SUM(
        EXISTS (
            SELECT 1
            FROM stg_products p
            WHERE TRIM(p.product_id) = TRIM(c.product_id)
        )
    ) AS whitespace_mismatches,

    SUM(
        NOT EXISTS (
            SELECT 1
            FROM stg_products p
            WHERE TRIM(p.product_id) = TRIM(c.product_id)
        )
    ) AS genuinely_missing_products

FROM stg_inventory c

WHERE c.product_id IS NOT NULL
AND TRIM(c.product_id) <> ''

AND NOT EXISTS (
    SELECT 1
    FROM stg_products p
    WHERE p.product_id = c.product_id
);

-- Find missing product IDs and their occurrence count

SELECT
    TRIM(c.product_id) AS missing_product_id,
    COUNT(*) AS affected_records

FROM stg_inventory c

WHERE c.product_id IS NOT NULL
AND TRIM(c.product_id) <> ''

AND NOT EXISTS (
    SELECT 1
    FROM stg_products p
    WHERE TRIM(p.product_id) = TRIM(c.product_id)
)

GROUP BY TRIM(c.product_id)

ORDER BY affected_records DESC;



-- Step 2.3: Check missing products across transactional tables

SELECT
    'Inventory' AS source_table,
    product_id,
    COUNT(*) AS occurrence_count
FROM stg_inventory
WHERE TRIM(product_id) IN ('P0016', 'P0047', 'P0060')
GROUP BY product_id

UNION ALL

SELECT
    'Purchase Orders',
    product_id,
    COUNT(*)
FROM stg_purchase_orders
WHERE TRIM(product_id) IN ('P0016', 'P0047', 'P0060')
GROUP BY product_id

UNION ALL

SELECT
    'Sales Orders',
    product_id,
    COUNT(*)
FROM stg_sales_orders
WHERE TRIM(product_id) IN ('P0016', 'P0047', 'P0060')
GROUP BY product_id

UNION ALL

SELECT
    'Returns',
    product_id,
    COUNT(*)
FROM stg_returns
WHERE TRIM(product_id) IN ('P0016', 'P0047', 'P0060')
GROUP BY product_id

ORDER BY product_id, source_table;


USE supply_chain_analytics;

-- Query 2.4.1: Inspect missing products in inventory

SELECT *
FROM stg_inventory
WHERE product_id IN ('P0016', 'P0047', 'P0060')
LIMIT 10;


-- Query 2.4.2: Inspect missing products in purchase orders

SELECT *
FROM stg_purchase_orders
WHERE product_id IN ('P0016', 'P0047', 'P0060')
LIMIT 10;


-- Query 2.4.3: Inspect missing products in sales orders

SELECT *
FROM stg_sales_orders
WHERE product_id IN ('P0016', 'P0047', 'P0060')
LIMIT 10;


-- Query 2.4.4: Inspect missing products in returns
SELECT *
FROM stg_returns
WHERE product_id IN ('P0016', 'P0047', 'P0060')
LIMIT 10;

USE supply_chain_analytics;

-- Step 2.5: Investigate supplier association
-- for missing product IDs

SELECT
    product_id,
    supplier_id,
    COUNT(*) AS purchase_order_count

FROM stg_purchase_orders

WHERE product_id IN ('P0016', 'P0047', 'P0060')

GROUP BY
    product_id,
    supplier_id

ORDER BY
    product_id,
    purchase_order_count DESC;














