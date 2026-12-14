# Database Schema Documentation
## Supply Chain & Inventory Analytics

### 1. Overview

The project uses a relational database structure to analyze supply chain operations across inventory, products, suppliers, purchase orders, sales orders, returns and warehouses.

The database architecture separates imported source data from cleaned analytical data.

**Source database:** `supply_chain_analytics`

**Analytical database:** `supply_chain_analytics_clean`

**SQL version:** MySQL 8.0+

### 2. Database Architecture

The project follows a two-layer structure.

| Layer | Database | Purpose |
|---|---|---|
| Staging Layer | supply_chain_analytics | Stores imported source tables |
| Analytical Layer | supply_chain_analytics_clean | Stores cleaned tables used for SQL analysis |

The staging tables use the `stg_` prefix.

The analytical tables use the `clean_` prefix.

### 3. Analytical Tables

The analytical database contains seven tables.

| Table | Business purpose | Records |
|---|---|---:|
| clean_inventory | Inventory snapshots by product and warehouse | 10,600 |
| clean_products | Product master information | 77 |
| clean_purchase_orders | Procurement and purchase-order records | 1,800 |
| clean_returns | Product return transactions | 295 |
| clean_sales_orders | Customer sales transactions | 5,719 |
| clean_suppliers | Supplier master information | 12 |
| clean_warehouses | Warehouse master information | 5 |

Record counts represent the cleaned analytical tables used in the project.

### 4. Table Structures

#### 4.1 clean_inventory

**Purpose:** Stores inventory snapshots for products across warehouses.

| Column | Description |
|---|---|
| inventory_id | Inventory record identifier |
| product_id | Product identifier |
| warehouse_id | Warehouse identifier |
| date_raw | Original inventory date value |
| inventory_date | Parsed inventory date |
| stock_on_hand | Available stock quantity |
| reorder_point | Stock level at which replenishment should be considered |
| safety_stock | Buffer stock maintained to reduce shortage risk |
| stock_quality_status | Indicates whether stock requires quality review |

#### 4.2 clean_products

**Purpose:** Stores product master data and pricing information.

| Column | Description |
|---|---|
| product_id | Product identifier |
| product_name | Product name |
| category | Product category |
| sub_category | Product subcategory |
| unit_cost | Current recorded cost per unit |
| unit_price | Current recorded selling price per unit |
| supplier_id | Associated supplier identifier |
| cost_quality_status | Indicates whether unit cost requires review |

#### 4.3 clean_purchase_orders

**Purpose:** Stores purchase-order information used for procurement and replenishment analysis.

| Column | Description |
|---|---|
| po_id | Purchase-order identifier |
| product_id | Ordered product |
| supplier_id | Supplier associated with the order |
| warehouse_id | Destination warehouse |
| order_date_raw | Original order date |
| expected_delivery_date_raw | Original expected delivery date |
| actual_delivery_date_raw | Original actual delivery date |
| order_date | Parsed order date |
| expected_delivery_date | Parsed expected delivery date |
| actual_delivery_date | Parsed actual delivery date |
| quantity_ordered | Quantity requested |
| quantity_received | Parsed received quantity |
| quantity_received_raw | Original received quantity value |
| status | Purchase-order status |
| received_quantity_quality_status | Indicates whether received quantity is missing, invalid or valid |

#### 4.4 clean_returns

**Purpose:** Stores product return transactions.

| Column | Description |
|---|---|
| return_id | Return record identifier |
| order_id | Related sales-order identifier |
| product_id | Returned product |
| return_date_raw | Original return date |
| return_date | Parsed return date |
| reason | Return reason |
| quantity | Returned quantity |

#### 4.5 clean_sales_orders

**Purpose:** Stores customer sales transactions and order fulfillment dates.

| Column | Description |
|---|---|
| order_id | Sales-order identifier |
| product_id | Sold product |
| warehouse_id | Warehouse associated with the order |
| customer_id | Customer identifier |
| order_date_raw | Original order date |
| ship_date_raw | Original shipping date |
| delivery_date_raw | Original delivery date |
| order_date | Parsed order date |
| ship_date | Parsed shipping date |
| delivery_date | Parsed delivery date |
| quantity | Quantity sold |
| status | Sales-order status |

#### 4.6 clean_suppliers

**Purpose:** Stores supplier master information.

| Column | Description |
|---|---|
| supplier_id | Supplier identifier |
| supplier_name | Supplier name |
| country | Supplier country |
| lead_time_days | Recorded supplier lead time in days |
| reliability_score | Recorded supplier reliability score |

#### 4.7 clean_warehouses

**Purpose:** Stores warehouse master information.

| Column | Description |
|---|---|
| warehouse_id | Warehouse identifier |
| warehouse_name | Warehouse name |
| location | Warehouse location |
| capacity | Recorded warehouse capacity |

### 5. Logical Table Relationships

The analytical model uses the following logical relationships.

| Parent table | Child table | Join column | Relationship |
|---|---|---|---|
| clean_products | clean_inventory | product_id | One-to-many |
| clean_warehouses | clean_inventory | warehouse_id | One-to-many |
| clean_suppliers | clean_products | supplier_id | One-to-many |
| clean_products | clean_purchase_orders | product_id | One-to-many |
| clean_suppliers | clean_purchase_orders | supplier_id | One-to-many |
| clean_warehouses | clean_purchase_orders | warehouse_id | One-to-many |
| clean_products | clean_sales_orders | product_id | One-to-many |
| clean_warehouses | clean_sales_orders | warehouse_id | One-to-many |
| clean_products | clean_returns | product_id | One-to-many |
| clean_sales_orders | clean_returns | order_id | One-to-many |

These relationships are logical join relationships used in SQL analysis.

**Important:** The cleaning script creates tables using `CREATE TABLE AS SELECT`. It does not declare database-level PRIMARY KEY or FOREIGN KEY constraints. The identifiers above are candidate business keys and join columns, subject to the uniqueness and referential-integrity checks performed during validation.

### 6. Simplified Relationship Diagram

```text
                    clean_suppliers
                          |
                          |
                    clean_products
                     /     |      \
                    /      |       \
                   /       |        \
        clean_inventory   clean_sales_orders   clean_purchase_orders
              |                  |
              |                  |
       clean_warehouses     clean_returns
              |
              |
       clean_purchase_orders
```

The diagram illustrates the main business relationships. The detailed relationship table above should be used as the authoritative join reference.

### 7. Database Design Considerations

- Staging and analytical data are separated to preserve the source-to-clean workflow.
- Descriptive master data is maintained separately from operational transaction data.
- Product, supplier and warehouse identifiers are used to connect related datasets.
- Inventory is analyzed using the latest available snapshot for each product and warehouse where required.
- Date conversion and quality-status fields are retained to support data-quality review.
- Referential integrity is assessed through SQL validation queries rather than enforced through declared foreign-key constraints.

### 8. Analytical Database Usage

All exploratory and advanced business analysis queries use:

```sql
USE supply_chain_analytics_clean;
```

The analytical tables provide a consistent foundation for inventory, procurement, sales, returns and warehouse analysis.

---

**Project:** Supply Chain & Inventory Analytics  
**Database:** MySQL  
**Analytical Layer:** supply_chain_analytics_clean