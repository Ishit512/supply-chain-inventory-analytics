
USE supply_chain_analytics_clean;

-- =====================================================
-- PHASE 4.2: CONSOLIDATED DATA QUALITY REPORT
-- MySQL 8.0.46
-- =====================================================

DROP TEMPORARY TABLE IF EXISTS temp_data_quality_report;

CREATE TEMPORARY TABLE temp_data_quality_report
(
    table_name VARCHAR(50),
    validation_category VARCHAR(50),
    validation_check VARCHAR(100),
    issue_count BIGINT,
    severity VARCHAR(20)
);


-- =====================================================
-- 1. PRIMARY KEY COMPLETENESS
-- =====================================================

INSERT INTO temp_data_quality_report

SELECT 'clean_inventory', 'Completeness',
       'Missing inventory_id',
       COUNT(*), 'Critical'
FROM clean_inventory
WHERE inventory_id IS NULL

UNION ALL

SELECT 'clean_products', 'Completeness',
       'Missing product_id',
       COUNT(*), 'Critical'
FROM clean_products
WHERE product_id IS NULL

UNION ALL

SELECT 'clean_purchase_orders', 'Completeness',
       'Missing po_id',
       COUNT(*), 'Critical'
FROM clean_purchase_orders
WHERE po_id IS NULL

UNION ALL

SELECT 'clean_returns', 'Completeness',
       'Missing return_id',
       COUNT(*), 'Critical'
FROM clean_returns
WHERE return_id IS NULL

UNION ALL

SELECT 'clean_sales_orders', 'Completeness',
       'Missing order_id',
       COUNT(*), 'Critical'
FROM clean_sales_orders
WHERE order_id IS NULL

UNION ALL

SELECT 'clean_suppliers', 'Completeness',
       'Missing supplier_id',
       COUNT(*), 'Critical'
FROM clean_suppliers
WHERE supplier_id IS NULL

UNION ALL

SELECT 'clean_warehouses', 'Completeness',
       'Missing warehouse_id',
       COUNT(*), 'Critical'
FROM clean_warehouses
WHERE warehouse_id IS NULL;


-- =====================================================
-- 2. PRIMARY KEY DUPLICATES
-- Count extra duplicate occurrences, not duplicate groups
-- =====================================================

INSERT INTO temp_data_quality_report

SELECT 'clean_inventory', 'Uniqueness',
       'Duplicate inventory_id',
       COUNT(*) - COUNT(DISTINCT inventory_id),
       'Critical'
FROM clean_inventory
WHERE inventory_id IS NOT NULL

UNION ALL

SELECT 'clean_products', 'Uniqueness',
       'Duplicate product_id',
       COUNT(*) - COUNT(DISTINCT product_id),
       'Critical'
FROM clean_products
WHERE product_id IS NOT NULL

UNION ALL

SELECT 'clean_purchase_orders', 'Uniqueness',
       'Duplicate po_id',
       COUNT(*) - COUNT(DISTINCT po_id),
       'Critical'
FROM clean_purchase_orders
WHERE po_id IS NOT NULL

UNION ALL

SELECT 'clean_returns', 'Uniqueness',
       'Duplicate return_id',
       COUNT(*) - COUNT(DISTINCT return_id),
       'Critical'
FROM clean_returns
WHERE return_id IS NOT NULL

UNION ALL

SELECT 'clean_sales_orders', 'Uniqueness',
       'Duplicate order_id',
       COUNT(*) - COUNT(DISTINCT order_id),
       'Critical'
FROM clean_sales_orders
WHERE order_id IS NOT NULL

UNION ALL

SELECT 'clean_suppliers', 'Uniqueness',
       'Duplicate supplier_id',
       COUNT(*) - COUNT(DISTINCT supplier_id),
       'Critical'
FROM clean_suppliers
WHERE supplier_id IS NOT NULL

UNION ALL

SELECT 'clean_warehouses', 'Uniqueness',
       'Duplicate warehouse_id',
       COUNT(*) - COUNT(DISTINCT warehouse_id),
       'Critical'
FROM clean_warehouses
WHERE warehouse_id IS NOT NULL;


-- =====================================================
-- 3. DATE VALIDATION
-- Nonblank values that could not be converted
-- =====================================================

INSERT INTO temp_data_quality_report

SELECT 'clean_inventory', 'Date Quality',
       'Invalid inventory dates',
       COUNT(*), 'High'
FROM clean_inventory
WHERE date_raw IS NOT NULL
  AND TRIM(date_raw) <> ''
  AND inventory_date IS NULL

UNION ALL

SELECT 'clean_inventory', 'Date Quality',
       'Missing inventory dates',
       COUNT(*), 'High'
FROM clean_inventory
WHERE date_raw IS NULL OR TRIM(date_raw) = ''

UNION ALL

SELECT 'clean_purchase_orders', 'Date Quality',
       'Invalid order dates',
       COUNT(*), 'High'
FROM clean_purchase_orders
WHERE order_date_raw IS NOT NULL
  AND TRIM(order_date_raw) <> ''
  AND order_date IS NULL

UNION ALL

SELECT 'clean_purchase_orders', 'Date Quality',
       'Invalid expected delivery dates',
       COUNT(*), 'High'
FROM clean_purchase_orders
WHERE expected_delivery_date_raw IS NOT NULL
  AND TRIM(expected_delivery_date_raw) <> ''
  AND expected_delivery_date IS NULL

UNION ALL

SELECT 'clean_purchase_orders', 'Date Quality',
       'Invalid actual delivery dates',
       COUNT(*), 'High'
FROM clean_purchase_orders
WHERE actual_delivery_date_raw IS NOT NULL
  AND TRIM(actual_delivery_date_raw) <> ''
  AND actual_delivery_date IS NULL

UNION ALL

SELECT 'clean_returns', 'Date Quality',
       'Invalid return dates',
       COUNT(*), 'High'
FROM clean_returns
WHERE return_date_raw IS NOT NULL
  AND TRIM(return_date_raw) <> ''
  AND return_date IS NULL

UNION ALL

SELECT 'clean_sales_orders', 'Date Quality',
       'Invalid sales order dates',
       COUNT(*), 'High'
FROM clean_sales_orders
WHERE order_date_raw IS NOT NULL
  AND TRIM(order_date_raw) <> ''
  AND order_date IS NULL

UNION ALL

SELECT 'clean_sales_orders', 'Date Quality',
       'Invalid shipping dates',
       COUNT(*), 'High'
FROM clean_sales_orders
WHERE ship_date_raw IS NOT NULL
  AND TRIM(ship_date_raw) <> ''
  AND ship_date IS NULL

UNION ALL

SELECT 'clean_sales_orders', 'Date Quality',
       'Invalid delivery dates',
       COUNT(*), 'High'
FROM clean_sales_orders
WHERE delivery_date_raw IS NOT NULL
  AND TRIM(delivery_date_raw) <> ''
  AND delivery_date IS NULL;


-- =====================================================
-- 4. NUMERIC VALIDATION
-- =====================================================

INSERT INTO temp_data_quality_report

SELECT 'clean_inventory', 'Numeric Quality',
       'Negative stock_on_hand',
       COUNT(*), 'High'
FROM clean_inventory
WHERE stock_on_hand < 0

UNION ALL

SELECT 'clean_inventory', 'Numeric Quality',
       'Negative reorder_point',
       COUNT(*), 'High'
FROM clean_inventory
WHERE reorder_point < 0

UNION ALL

SELECT 'clean_inventory', 'Numeric Quality',
       'Negative safety_stock',
       COUNT(*), 'High'
FROM clean_inventory
WHERE safety_stock < 0

UNION ALL

SELECT 'clean_products', 'Numeric Quality',
       'Negative unit_cost',
       COUNT(*), 'High'
FROM clean_products
WHERE unit_cost < 0

UNION ALL

SELECT 'clean_products', 'Numeric Quality',
       'Negative unit_price',
       COUNT(*), 'High'
FROM clean_products
WHERE unit_price < 0

UNION ALL

SELECT 'clean_purchase_orders', 'Numeric Quality',
       'Negative quantity_ordered',
       COUNT(*), 'High'
FROM clean_purchase_orders
WHERE quantity_ordered < 0

UNION ALL

SELECT 'clean_purchase_orders', 'Numeric Quality',
       'Negative quantity_received',
       COUNT(*), 'High'
FROM clean_purchase_orders
WHERE quantity_received < 0

UNION ALL

SELECT 'clean_sales_orders', 'Numeric Quality',
       'Negative sales quantity',
       COUNT(*), 'High'
FROM clean_sales_orders
WHERE quantity < 0

UNION ALL

SELECT 'clean_returns', 'Numeric Quality',
       'Negative return quantity',
       COUNT(*), 'High'
FROM clean_returns
WHERE quantity < 0

UNION ALL

SELECT 'clean_suppliers', 'Numeric Quality',
       'Negative supplier lead time',
       COUNT(*), 'High'
FROM clean_suppliers
WHERE lead_time_days < 0

UNION ALL

SELECT 'clean_warehouses', 'Numeric Quality',
       'Negative warehouse capacity',
       COUNT(*), 'High'
FROM clean_warehouses
WHERE capacity < 0;


-- =====================================================
-- 5. BUSINESS RULE VALIDATION
-- =====================================================

INSERT INTO temp_data_quality_report

SELECT 'clean_purchase_orders', 'Business Rules',
       'Received quantity exceeds ordered quantity',
       COUNT(*), 'High'
FROM clean_purchase_orders
WHERE quantity_received > quantity_ordered

UNION ALL

SELECT 'clean_purchase_orders', 'Business Rules',
       'Actual delivery before order date',
       COUNT(*), 'High'
FROM clean_purchase_orders
WHERE actual_delivery_date IS NOT NULL
  AND order_date IS NOT NULL
  AND actual_delivery_date < order_date

UNION ALL

SELECT 'clean_purchase_orders', 'Business Rules',
       'Expected delivery before order date',
       COUNT(*), 'High'
FROM clean_purchase_orders
WHERE expected_delivery_date IS NOT NULL
  AND order_date IS NOT NULL
  AND expected_delivery_date < order_date

UNION ALL

SELECT 'clean_sales_orders', 'Business Rules',
       'Shipping date before order date',
       COUNT(*), 'High'
FROM clean_sales_orders
WHERE ship_date IS NOT NULL
  AND order_date IS NOT NULL
  AND ship_date < order_date

UNION ALL

SELECT 'clean_sales_orders', 'Business Rules',
       'Delivery date before order date',
       COUNT(*), 'High'
FROM clean_sales_orders
WHERE delivery_date IS NOT NULL
  AND order_date IS NOT NULL
  AND delivery_date < order_date

UNION ALL

SELECT 'clean_sales_orders', 'Business Rules',
       'Delivery date before shipping date',
       COUNT(*), 'High'
FROM clean_sales_orders
WHERE delivery_date IS NOT NULL
  AND ship_date IS NOT NULL
  AND delivery_date < ship_date;


-- =====================================================
-- 6. FOREIGN KEY VALIDATION
-- =====================================================

INSERT INTO temp_data_quality_report

SELECT 'clean_inventory', 'Referential Integrity',
       'Inventory product references missing',
       COUNT(*), 'High'
FROM clean_inventory c
WHERE c.product_id IS NOT NULL
  AND NOT EXISTS (
      SELECT 1 FROM clean_products p
      WHERE p.product_id = c.product_id
  )

UNION ALL

SELECT 'clean_inventory', 'Referential Integrity',
       'Inventory warehouse references missing',
       COUNT(*), 'High'
FROM clean_inventory c
WHERE c.warehouse_id IS NOT NULL
  AND NOT EXISTS (
      SELECT 1 FROM clean_warehouses w
      WHERE w.warehouse_id = c.warehouse_id
  )

UNION ALL

SELECT 'clean_products', 'Referential Integrity',
       'Product supplier references missing',
       COUNT(*), 'High'
FROM clean_products c
WHERE c.supplier_id IS NOT NULL
  AND NOT EXISTS (
      SELECT 1 FROM clean_suppliers s
      WHERE s.supplier_id = c.supplier_id
  )

UNION ALL

SELECT 'clean_purchase_orders', 'Referential Integrity',
       'Purchase order product references missing',
       COUNT(*), 'High'
FROM clean_purchase_orders c
WHERE c.product_id IS NOT NULL
  AND NOT EXISTS (
      SELECT 1 FROM clean_products p
      WHERE p.product_id = c.product_id
  )

UNION ALL

SELECT 'clean_purchase_orders', 'Referential Integrity',
       'Purchase order supplier references missing',
       COUNT(*), 'High'
FROM clean_purchase_orders c
WHERE c.supplier_id IS NOT NULL
  AND NOT EXISTS (
      SELECT 1 FROM clean_suppliers s
      WHERE s.supplier_id = c.supplier_id
  )

UNION ALL

SELECT 'clean_purchase_orders', 'Referential Integrity',
       'Purchase order warehouse references missing',
       COUNT(*), 'High'
FROM clean_purchase_orders c
WHERE c.warehouse_id IS NOT NULL
  AND NOT EXISTS (
      SELECT 1 FROM clean_warehouses w
      WHERE w.warehouse_id = c.warehouse_id
  )

UNION ALL

SELECT 'clean_sales_orders', 'Referential Integrity',
       'Sales order product references missing',
       COUNT(*), 'High'
FROM clean_sales_orders c
WHERE c.product_id IS NOT NULL
  AND NOT EXISTS (
      SELECT 1 FROM clean_products p
      WHERE p.product_id = c.product_id
  )

UNION ALL

SELECT 'clean_sales_orders', 'Referential Integrity',
       'Sales order warehouse references missing',
       COUNT(*), 'High'
FROM clean_sales_orders c
WHERE c.warehouse_id IS NOT NULL
  AND NOT EXISTS (
      SELECT 1 FROM clean_warehouses w
      WHERE w.warehouse_id = c.warehouse_id
  )

UNION ALL

SELECT 'clean_returns', 'Referential Integrity',
       'Return product references missing',
       COUNT(*), 'High'
FROM clean_returns c
WHERE c.product_id IS NOT NULL
  AND NOT EXISTS (
      SELECT 1 FROM clean_products p
      WHERE p.product_id = c.product_id
  )

UNION ALL

SELECT 'clean_returns', 'Referential Integrity',
       'Return sales order references missing',
       COUNT(*), 'High'
FROM clean_returns c
WHERE c.order_id IS NOT NULL
  AND NOT EXISTS (
      SELECT 1 FROM clean_sales_orders s
      WHERE s.order_id = c.order_id
  );


-- =====================================================
-- 7. DISPLAY CONSOLIDATED REPORT
-- =====================================================

SELECT
    table_name,
    validation_category,
    validation_check,
    issue_count,
    CASE
        WHEN issue_count = 0 THEN 'PASS'
        ELSE 'REVIEW'
    END AS validation_status,
    severity
FROM temp_data_quality_report
ORDER BY
    CASE
        WHEN issue_count > 0 THEN 0
        ELSE 1
    END,
    validation_category,
    table_name;
