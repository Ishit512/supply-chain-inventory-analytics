
-- ============================================================
-- PROJECT: SUPPLY CHAIN ANALYTICS
-- PHASE 4: DATA CLEANING PIPELINE
-- SOURCE: supply_chain_analytics
-- TARGET: supply_chain_analytics_clean
-- MYSQL: 8.0+
-- ============================================================

CREATE DATABASE IF NOT EXISTS supply_chain_analytics_clean;

USE supply_chain_analytics_clean;

-- ============================================================
-- 1. CLEAN INVENTORY
-- ============================================================

DROP TABLE IF EXISTS clean_inventory;

CREATE TABLE clean_inventory AS
SELECT
    NULLIF(UPPER(TRIM(inventory_id)), '') AS inventory_id,
    NULLIF(UPPER(TRIM(product_id)), '') AS product_id,
    NULLIF(UPPER(TRIM(warehouse_id)), '') AS warehouse_id,

    NULLIF(TRIM(date), '') AS date_raw,

    CASE
        WHEN TRIM(date) REGEXP '^[0-9]{4}-[0-9]{2}-[0-9]{2}$'
        THEN STR_TO_DATE(TRIM(date), '%Y-%m-%d')
        ELSE NULL
    END AS inventory_date,

    stock_on_hand,
    reorder_point,
    safety_stock,

    CASE
        WHEN stock_on_hand IS NULL THEN 'MISSING_STOCK'
        WHEN stock_on_hand < 0 THEN 'NEGATIVE_STOCK'
        WHEN stock_on_hand < reorder_point THEN 'BELOW_REORDER_POINT'
        ELSE 'VALID'
    END AS stock_quality_status

FROM supply_chain_analytics.stg_inventory;


-- ============================================================
-- 2. CLEAN PRODUCTS
-- ============================================================

DROP TABLE IF EXISTS clean_products;

CREATE TABLE clean_products AS
SELECT
    NULLIF(UPPER(TRIM(product_id)), '') AS product_id,
    NULLIF(TRIM(product_name), '') AS product_name,
    NULLIF(TRIM(category), '') AS category,
    NULLIF(TRIM(sub_category), '') AS sub_category,

    unit_cost,
    unit_price,

    NULLIF(UPPER(TRIM(supplier_id)), '') AS supplier_id,

    CASE
        WHEN unit_cost IS NULL THEN 'MISSING_COST'
        WHEN unit_cost < 0 THEN 'NEGATIVE_COST'
        WHEN unit_price IS NULL THEN 'MISSING_SELLING_PRICE'
        WHEN unit_price < 0 THEN 'NEGATIVE_SELLING_PRICE'
        WHEN unit_price < unit_cost THEN 'SELLING_BELOW_COST'
        ELSE 'VALID'
    END AS product_quality_status

FROM supply_chain_analytics.stg_products;


-- ============================================================
-- 3. CLEAN PURCHASE ORDERS
-- ============================================================

DROP TABLE IF EXISTS clean_purchase_orders;

CREATE TABLE clean_purchase_orders AS
SELECT
    NULLIF(UPPER(TRIM(po_id)), '') AS po_id,
    NULLIF(UPPER(TRIM(product_id)), '') AS product_id,
    NULLIF(UPPER(TRIM(supplier_id)), '') AS supplier_id,
    NULLIF(UPPER(TRIM(warehouse_id)), '') AS warehouse_id,

    NULLIF(TRIM(order_date), '') AS order_date_raw,
    NULLIF(TRIM(expected_delivery_date), '') AS expected_delivery_date_raw,
    NULLIF(TRIM(actual_delivery_date), '') AS actual_delivery_date_raw,

    CASE
        WHEN TRIM(order_date) REGEXP '^[0-9]{4}-[0-9]{2}-[0-9]{2}$'
        THEN STR_TO_DATE(TRIM(order_date), '%Y-%m-%d')
        ELSE NULL
    END AS order_date,

    CASE
        WHEN TRIM(expected_delivery_date) REGEXP '^[0-9]{4}-[0-9]{2}-[0-9]{2}$'
        THEN STR_TO_DATE(TRIM(expected_delivery_date), '%Y-%m-%d')
        ELSE NULL
    END AS expected_delivery_date,

    CASE
        WHEN TRIM(actual_delivery_date) REGEXP '^[0-9]{4}-[0-9]{2}-[0-9]{2}$'
        THEN STR_TO_DATE(TRIM(actual_delivery_date), '%Y-%m-%d')
        ELSE NULL
    END AS actual_delivery_date,

    quantity_ordered,

    NULLIF(TRIM(quantity_received), '') AS quantity_received_raw,

    CASE
        WHEN TRIM(quantity_received) REGEXP '^[0-9]+$'
        THEN CAST(TRIM(quantity_received) AS UNSIGNED)
        ELSE NULL
    END AS quantity_received,

    NULLIF(UPPER(TRIM(status)), '') AS status,

    CASE
        WHEN quantity_received IS NULL
          OR TRIM(quantity_received) = ''
            THEN 'MISSING'
        WHEN TRIM(quantity_received) NOT REGEXP '^[0-9]+$'
            THEN 'INVALID_NUMERIC_VALUE'
        ELSE 'VALID'
    END AS received_quantity_quality_status,

    CASE
        WHEN STR_TO_DATE(TRIM(order_date), '%Y-%m-%d') IS NULL
            THEN 'INVALID_OR_MISSING_ORDER_DATE'
        WHEN STR_TO_DATE(TRIM(expected_delivery_date), '%Y-%m-%d') IS NULL
            THEN 'INVALID_OR_MISSING_EXPECTED_DATE'
        WHEN STR_TO_DATE(TRIM(expected_delivery_date), '%Y-%m-%d')
             < STR_TO_DATE(TRIM(order_date), '%Y-%m-%d')
            THEN 'REVIEW_DATE_SEQUENCE'
        ELSE 'VALID'
    END AS delivery_date_quality_status

FROM supply_chain_analytics.stg_purchase_orders;


-- ============================================================
-- 4. CLEAN RETURNS
-- ============================================================

DROP TABLE IF EXISTS clean_returns;

CREATE TABLE clean_returns AS
SELECT
    NULLIF(UPPER(TRIM(return_id)), '') AS return_id,
    NULLIF(UPPER(TRIM(order_id)), '') AS order_id,
    NULLIF(UPPER(TRIM(product_id)), '') AS product_id,

    NULLIF(TRIM(return_date), '') AS return_date_raw,

    CASE
        WHEN TRIM(return_date) REGEXP '^[0-9]{4}-[0-9]{2}-[0-9]{2}$'
        THEN STR_TO_DATE(TRIM(return_date), '%Y-%m-%d')
        ELSE NULL
    END AS return_date,

    NULLIF(TRIM(reason), '') AS reason,
    quantity

FROM supply_chain_analytics.stg_returns;


-- ============================================================
-- 5. CLEAN SALES ORDERS
-- ============================================================


-- ============================================================
-- 5. CLEAN SALES ORDERS
-- ============================================================

DROP TABLE IF EXISTS clean_sales_orders;

CREATE TABLE clean_sales_orders AS
SELECT
    NULLIF(UPPER(TRIM(order_id)), '') AS order_id,
    NULLIF(UPPER(TRIM(product_id)), '') AS product_id,
    NULLIF(UPPER(TRIM(warehouse_id)), '') AS warehouse_id,
    NULLIF(UPPER(TRIM(customer_id)), '') AS customer_id,

    NULLIF(TRIM(order_date), '') AS order_date_raw,
    NULLIF(TRIM(ship_date), '') AS ship_date_raw,
    NULLIF(TRIM(delivery_date), '') AS delivery_date_raw,

    CASE
        WHEN TRIM(order_date) REGEXP '^[0-9]{4}-[0-9]{2}-[0-9]{2}$'
        THEN STR_TO_DATE(NULLIF(TRIM(order_date), ''), '%Y-%m-%d')
        ELSE NULL
    END AS order_date,

    CASE
        WHEN TRIM(ship_date) REGEXP '^[0-9]{4}-[0-9]{2}-[0-9]{2}$'
        THEN STR_TO_DATE(NULLIF(TRIM(ship_date), ''), '%Y-%m-%d')
        ELSE NULL
    END AS ship_date,

    CASE
        WHEN TRIM(delivery_date) REGEXP '^[0-9]{4}-[0-9]{2}-[0-9]{2}$'
        THEN STR_TO_DATE(NULLIF(TRIM(delivery_date), ''), '%Y-%m-%d')
        ELSE NULL
    END AS delivery_date,

    quantity,
    NULLIF(UPPER(TRIM(status)), '') AS status,

    CASE
        WHEN NULLIF(TRIM(order_date), '') IS NULL
            THEN 'MISSING_ORDER_DATE'

        WHEN TRIM(order_date) NOT REGEXP
             '^[0-9]{4}-[0-9]{2}-[0-9]{2}$'
            THEN 'INVALID_ORDER_DATE'

        WHEN STR_TO_DATE(NULLIF(TRIM(order_date), ''), '%Y-%m-%d') IS NULL
            THEN 'INVALID_ORDER_DATE'

        WHEN NULLIF(TRIM(ship_date), '') IS NULL
            THEN 'MISSING_SHIP_DATE'

        WHEN TRIM(ship_date) NOT REGEXP
             '^[0-9]{4}-[0-9]{2}-[0-9]{2}$'
            THEN 'INVALID_SHIP_DATE'

        WHEN STR_TO_DATE(NULLIF(TRIM(ship_date), ''), '%Y-%m-%d') IS NULL
            THEN 'INVALID_SHIP_DATE'

        WHEN STR_TO_DATE(NULLIF(TRIM(ship_date), ''), '%Y-%m-%d')
             < STR_TO_DATE(NULLIF(TRIM(order_date), ''), '%Y-%m-%d')
            THEN 'REVIEW_SHIPPING_SEQUENCE'

        WHEN NULLIF(TRIM(delivery_date), '') IS NOT NULL
         AND STR_TO_DATE(NULLIF(TRIM(delivery_date), ''), '%Y-%m-%d')
             < STR_TO_DATE(NULLIF(TRIM(ship_date), ''), '%Y-%m-%d')
            THEN 'REVIEW_DELIVERY_SEQUENCE'

        ELSE 'VALID'
    END AS date_quality_status

FROM supply_chain_analytics.stg_sales_orders;



-- ============================================================
-- 6. CLEAN SUPPLIERS
-- ============================================================

DROP TABLE IF EXISTS clean_suppliers;

CREATE TABLE clean_suppliers AS
SELECT
    NULLIF(UPPER(TRIM(supplier_id)), '') AS supplier_id,
    NULLIF(TRIM(supplier_name), '') AS supplier_name,
    NULLIF(TRIM(country), '') AS country,
    lead_time_days,
    reliability_score,

    CASE
        WHEN reliability_score IS NULL THEN 'MISSING_SCORE'
        WHEN reliability_score < 0 OR reliability_score > 100
            THEN 'INVALID_SCORE'
        ELSE 'VALID'
    END AS supplier_quality_status

FROM supply_chain_analytics.stg_suppliers;


-- ============================================================
-- 7. CLEAN WAREHOUSES
-- ============================================================

DROP TABLE IF EXISTS clean_warehouses;

CREATE TABLE clean_warehouses AS
SELECT
    NULLIF(UPPER(TRIM(warehouse_id)), '') AS warehouse_id,
    NULLIF(TRIM(warehouse_name), '') AS warehouse_name,
    NULLIF(TRIM(location), '') AS location,
    capacity,

    CASE
        WHEN capacity IS NULL THEN 'MISSING_CAPACITY'
        WHEN capacity < 0 THEN 'INVALID_CAPACITY'
        ELSE 'VALID'
    END AS warehouse_quality_status

FROM supply_chain_analytics.stg_warehouses;


-- ============================================================
-- 8. CREATE PERFORMANCE INDEXES
-- ============================================================


-- ============================================================
-- 8. CREATE PERFORMANCE INDEXES
-- Prefix indexes for TEXT-based identifier columns
-- ============================================================

CREATE INDEX idx_inventory_product
    ON clean_inventory(product_id(20));

CREATE INDEX idx_inventory_warehouse
    ON clean_inventory(warehouse_id(20));

CREATE INDEX idx_inventory_date
    ON clean_inventory(inventory_date);

CREATE INDEX idx_products_supplier
    ON clean_products(supplier_id(20));

CREATE INDEX idx_po_product
    ON clean_purchase_orders(product_id(20));

CREATE INDEX idx_po_supplier
    ON clean_purchase_orders(supplier_id(20));

CREATE INDEX idx_po_warehouse
    ON clean_purchase_orders(warehouse_id(20));

CREATE INDEX idx_po_order_date
    ON clean_purchase_orders(order_date);

CREATE INDEX idx_returns_order
    ON clean_returns(order_id(20));

CREATE INDEX idx_returns_product
    ON clean_returns(product_id(20));

CREATE INDEX idx_sales_product
    ON clean_sales_orders(product_id(20));

CREATE INDEX idx_sales_warehouse
    ON clean_sales_orders(warehouse_id(20));

CREATE INDEX idx_sales_order_date
    ON clean_sales_orders(order_date);



-- ============================================================
-- 9. SOURCE VS CLEANED ROW COUNT COMPARISON
-- ============================================================

SELECT
    'inventory' AS table_name,
    (SELECT COUNT(*) FROM supply_chain_analytics.stg_inventory)
        AS source_rows,
    (SELECT COUNT(*) FROM clean_inventory)
        AS cleaned_rows

UNION ALL

SELECT
    'products',
    (SELECT COUNT(*) FROM supply_chain_analytics.stg_products),
    (SELECT COUNT(*) FROM clean_products)

UNION ALL

SELECT
    'purchase_orders',
    (SELECT COUNT(*) FROM supply_chain_analytics.stg_purchase_orders),
    (SELECT COUNT(*) FROM clean_purchase_orders)

UNION ALL

SELECT
    'returns',
    (SELECT COUNT(*) FROM supply_chain_analytics.stg_returns),
    (SELECT COUNT(*) FROM clean_returns)

UNION ALL

SELECT
    'sales_orders',
    (SELECT COUNT(*) FROM supply_chain_analytics.stg_sales_orders),
    (SELECT COUNT(*) FROM clean_sales_orders)

UNION ALL

SELECT
    'suppliers',
    (SELECT COUNT(*) FROM supply_chain_analytics.stg_suppliers),
    (SELECT COUNT(*) FROM clean_suppliers)

UNION ALL

SELECT
    'warehouses',
    (SELECT COUNT(*) FROM supply_chain_analytics.stg_warehouses),
    (SELECT COUNT(*) FROM clean_warehouses);


-- ============================================================
-- END OF PHASE 4
-- ============================================================
