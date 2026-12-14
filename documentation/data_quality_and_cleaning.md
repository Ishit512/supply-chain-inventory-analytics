# Data Quality Assessment and Cleaning Documentation
## Supply Chain & Inventory Analytics

### 1. Objective

The objective of this phase was to assess the quality of the source datasets and prepare consistent analytical tables for SQL-based business analysis.

The process separates source data from cleaned data so that transformations can be reviewed and the original imported records remain available for reference.

### 2. Data Preparation Architecture

The project uses two databases:

| Database | Purpose |
|---|---|
| supply_chain_analytics | Source and staging data |
| supply_chain_analytics_clean | Cleaned analytical data |

The source tables were organized using the `stg_` prefix.

The cleaned analytical tables were created using the `clean_` prefix.

The cleaning process used SQL transformations with `CREATE TABLE AS SELECT`.

### 3. Source and Cleaned Record Counts

| Table | Source records | Cleaned records |
|---|---:|---:|
| Inventory | 10,600 | 10,600 |
| Products | 77 | 77 |
| Purchase Orders | 1,800 | 1,800 |
| Returns | 295 | 295 |
| Sales Orders | 5,719 | 5,719 |
| Suppliers | 12 | 12 |
| Warehouses | 5 | 5 |
| **Total** | **28,508** | **28,508** |

The counts represent the actual table records, excluding spreadsheet header rows.

The cleaning process retained the source row counts. This does not mean every source value was valid; invalid, missing and unmatched values were assessed separately.

### 4. Data Quality Dimensions

The project assessed data quality across the following dimensions.

| Dimension | What was checked | Business importance |
|---|---|---|
| Completeness | Missing identifiers, dates and values | Prevents incomplete analysis |
| Uniqueness | Duplicate business identifiers | Prevents duplicate records |
| Validity | Invalid dates and numeric values | Ensures values follow expected formats |
| Consistency | Standardized identifiers and text fields | Supports reliable joins |
| Referential Integrity | Unmatched product, supplier, warehouse and order references | Identifies disconnected records |
| Business Rules | Invalid quantities and date sequences | Identifies operational inconsistencies |

### 5. Cleaning Transformations Performed

#### 5.1 Identifier Standardization

Identifiers such as product IDs, supplier IDs, warehouse IDs and transaction IDs were standardized using:

- `TRIM()` to remove surrounding whitespace.
- `UPPER()` to standardize identifier casing.
- `NULLIF(value, '')` to convert blank strings into NULL values.

This helped reduce mismatches caused by inconsistent identifier formatting.

#### 5.2 Text Standardization

Relevant descriptive fields were trimmed to remove unnecessary surrounding whitespace.

Examples include:

- Product names
- Categories and subcategories
- Supplier names
- Warehouse names
- Locations
- Return reasons

Blank text fields were converted to NULL where the cleaning query applied `NULLIF()`.

#### 5.3 Date Conversion

Date fields were converted into MySQL DATE values using `STR_TO_DATE()`.

The conversion checked whether the source value followed the expected `YYYY-MM-DD` format using regular expressions.

Date columns included:

- Inventory date
- Purchase order date
- Expected delivery date
- Actual delivery date
- Return date
- Sales order date
- Shipping date
- Delivery date

Original date values were retained in separate raw columns where implemented.

Values that did not satisfy the expected format were assigned NULL in the parsed date column, allowing them to be identified during validation.

#### 5.4 Numeric Value Handling

Purchase-order received quantities required additional handling.

The cleaning query checked whether the original value contained only non-negative whole-number digits before converting it to an unsigned integer.

A quality-status column was also created:

| Status | Meaning |
|---|---|
| MISSING | Original received quantity was blank or NULL |
| INVALID_NUMERIC_VALUE | Value did not satisfy the numeric format check |
| VALID | Value passed the format check |

The original value was retained in `quantity_received_raw` for traceability.

#### 5.5 Quality Status Columns

Additional status fields were created to identify values that may require review.

| Table | Quality column | Purpose |
|---|---|---|
| clean_inventory | stock_quality_status | Flags negative or missing stock |
| clean_products | cost_quality_status | Flags negative or missing product cost |
| clean_purchase_orders | received_quantity_quality_status | Flags missing or invalid received quantities |

These fields help distinguish potentially unreliable values from records that passed the implemented checks.

### 6. Data Quality Validation

A consolidated SQL validation process was developed to assess the cleaned analytical tables.

#### 6.1 Primary Identifier Completeness

Checked for missing identifiers in:

- inventory_id
- product_id
- po_id
- return_id
- order_id
- supplier_id
- warehouse_id

#### 6.2 Duplicate Identifier Checks

Checked whether the expected business identifiers contained duplicate occurrences.

The validation calculated additional duplicate occurrences using:

`COUNT(*) - COUNT(DISTINCT identifier)`

This check was applied to the main record identifiers across all seven tables.

#### 6.3 Date Quality Checks

Checked for:

- Missing inventory dates.
- Invalid inventory dates.
- Invalid purchase-order dates.
- Invalid expected and actual delivery dates.
- Invalid return dates.
- Invalid sales, shipping and delivery dates.

#### 6.4 Numeric Quality Checks

Checked for negative values in important numeric fields, including:

- Stock on hand.
- Reorder point.
- Safety stock.
- Unit cost and unit price.
- Ordered and received quantities.
- Sales and return quantities.
- Supplier lead time.
- Warehouse capacity.

#### 6.5 Business Rule Validation

Checked for operational inconsistencies such as:

- Received quantity exceeding ordered quantity.
- Actual delivery date occurring before order date.
- Expected delivery date occurring before order date.
- Shipping date occurring before sales order date.
- Delivery date occurring before order date or shipping date.

#### 6.6 Referential Integrity Checks

The project used `NOT EXISTS` queries to identify records referencing missing parent records.

The relationships checked included:

- Inventory to products.
- Inventory to warehouses.
- Products to suppliers.
- Purchase orders to products.
- Purchase orders to suppliers.
- Purchase orders to warehouses.
- Sales orders to products.
- Sales orders to warehouses.
- Returns to products.
- Returns to sales orders.

### 7. Referential Integrity Findings

The staging relationship checks identified unmatched references in several tables.

| Relationship | Unmatched records |
|---|---:|
| Inventory → Products | 477 |
| Inventory → Warehouses | 0 |
| Products → Suppliers | 0 |
| Purchase Orders → Products | 73 |
| Purchase Orders → Suppliers | 0 |
| Purchase Orders → Warehouses | 0 |
| Sales Orders → Products | 190 |
| Sales Orders → Warehouses | 0 |
| Returns → Products | 10 |
| Returns → Sales Orders | 22 |
| **Total** | **772** |

These unmatched records indicate that some child records reference identifiers that are not present in the corresponding parent table.

They should not automatically be deleted because they may contain useful operational information.

The project retained the analytical tables and used validation results to understand where joins could exclude unmatched records.

### 8. Important Purchase-Order Data Limitation

Purchase-order received quantities required special attention.

The original source values and cleaned numeric values did not behave as expected during downstream analysis.

The subsequent review found that all 1,800 cleaned `quantity_received` values were NULL, while 1,792 source values appeared numeric and 8 were missing.

This means the received-quantity field could not be treated as reliable confirmed supply in the final replenishment analysis.

The original raw values were retained for investigation.

This limitation was explicitly considered in the purchase-planning and replenishment analysis rather than assuming that every open or partially received purchase order represented confirmed incoming stock.

### 9. Cleaning and Validation Approach

The project follows an important distinction:

**Cleaning** prepares and standardizes data.

**Validation** checks whether the resulting data meets expected quality and business rules.

Passing a formatting transformation does not automatically prove that a value is operationally correct.

For example:

- A valid date format may still represent an incorrect business date.
- A numeric quantity may still be inconsistent with the ordered quantity.
- A standardized product ID may still not exist in the product master.
- A purchase-order status may not match the actual received quantity.

Therefore, the project uses separate validation queries after creating the cleaned tables.

### 10. Known Data Limitations

The following limitations were considered during business analysis:

1. Some inventory records represent older snapshots and may not reflect current physical stock.
2. Purchase-order received quantities could not be reliably used as confirmed incoming supply.
3. Some transaction records contain unmatched product or sales-order references.
4. Recent sales observations are limited in parts of the dataset, affecting demand-based conclusions.
5. Product cost and selling price are current master values and may differ from historical transaction values.
6. The source dataset does not provide a complete independent goods-receipt or stock-movement history.

These limitations affect how confidently certain business metrics can be interpreted.

### 11. Final Outcome

The data preparation phase produced seven cleaned analytical tables while retaining the original staging layer.

The project implemented:

- Identifier and text standardization.
- Date parsing and raw-value retention.
- Numeric conversion with quality indicators.
- Missing-value and duplicate checks.
- Business-rule validation.
- Referential-integrity assessment.
- Consolidated data-quality reporting.

The resulting analytical database provided the foundation for exploratory data analysis and advanced SQL business analysis.

The approach emphasizes traceability, validation and responsible interpretation of operational data rather than assuming that all source records are automatically reliable.

---

**Project:** Supply Chain & Inventory Analytics  
**Database:** MySQL 8.0+  
**Source Layer:** supply_chain_analytics  
**Analytical Layer:** supply_chain_analytics_clean