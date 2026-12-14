
USE supply_chain_analytics;

-- 1. Inventory
SELECT
    'stg_inventory' AS table_name,
    COUNT(*) AS total_rows,
    COUNT(DISTINCT inventory_id) AS unique_ids,
    SUM(inventory_id IS NULL OR TRIM(inventory_id) = '') AS missing_ids
FROM stg_inventory

UNION ALL

-- 2. Products
SELECT
    'stg_products',
    COUNT(*),
    COUNT(DISTINCT product_id),
    SUM(product_id IS NULL OR TRIM(product_id) = '')
FROM stg_products

UNION ALL

-- 3. Purchase Orders
SELECT
    'stg_purchase_orders',
    COUNT(*),
    COUNT(DISTINCT po_id),
    SUM(po_id IS NULL OR TRIM(po_id) = '')
FROM stg_purchase_orders

UNION ALL

-- 4. Returns
SELECT
    'stg_returns',
    COUNT(*),
    COUNT(DISTINCT return_id),
    SUM(return_id IS NULL OR TRIM(return_id) = '')
FROM stg_returns

UNION ALL

-- 5. Sales Orders
SELECT
    'stg_sales_orders',
    COUNT(*),
    COUNT(DISTINCT order_id),
    SUM(order_id IS NULL OR TRIM(order_id) = '')
FROM stg_sales_orders

UNION ALL

-- 6. Suppliers
SELECT
    'stg_suppliers',
    COUNT(*),
    COUNT(DISTINCT supplier_id),
    SUM(supplier_id IS NULL OR TRIM(supplier_id) = '')
FROM stg_suppliers

UNION ALL

-- 7. Warehouses
SELECT
    'stg_warehouses',
    COUNT(*),
    COUNT(DISTINCT warehouse_id),
    SUM(warehouse_id IS NULL OR TRIM(warehouse_id) = '')
FROM stg_warehouses;
