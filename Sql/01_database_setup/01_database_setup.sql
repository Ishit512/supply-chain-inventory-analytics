CREATE DATABASE supply_chain_analytics;
USE supply_chain_analytics;

RENAME TABLE
    inventory_clean TO stg_inventory,
    products_clean TO stg_products,
    purchase_orders_clean TO stg_purchase_orders,
    returns_clean TO stg_returns,
    sales_orders_clean TO stg_sales_orders,
    suppliers_clean TO stg_suppliers,
    warehouses_clean TO stg_warehouses;
    SHOW TABLES;
    -- 1. Inventory
DESCRIBE stg_inventory;

-- 2. Products
DESCRIBE stg_products;

-- 3. Purchase Orders
DESCRIBE stg_purchase_orders;

-- 4. Returns
DESCRIBE stg_returns;

-- 5. Sales Orders
DESCRIBE stg_sales_orders;

-- 6. Suppliers
DESCRIBE stg_suppliers;

-- 7. Warehouses
DESCRIBE stg_warehouses;


    