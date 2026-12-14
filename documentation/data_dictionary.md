# Data Dictionary
## Supply Chain & Inventory Analytics

### 1. Purpose

This data dictionary defines the important columns used across the seven cleaned analytical tables.

It explains the meaning of each field and how it is used in supply chain analysis.

### 2. Inventory — clean_inventory

| Column | Business meaning | Analytical use |
|---|---|---|
| inventory_id | Unique inventory record identifier | Record tracking |
| product_id | Identifies the product | Product-level analysis |
| warehouse_id | Identifies the warehouse holding stock | Warehouse comparison |
| date_raw | Original date received from the source | Data-quality traceability |
| inventory_date | Converted inventory snapshot date | Time-based inventory analysis |
| stock_on_hand | Quantity currently recorded in stock | Stock availability |
| reorder_point | Stock threshold that triggers replenishment review | Reorder analysis |
| safety_stock | Additional buffer quantity | Shortage-risk analysis |
| stock_quality_status | Quality flag for stock values | Data-quality monitoring |

**Important calculations:**

- Inventory cost value = `stock_on_hand × unit_cost`
- Potential selling value = `stock_on_hand × unit_price`
- Replenishment gap = based on stock position and replenishment requirements.

Inventory snapshots must be interpreted using their dates. An older snapshot may not represent current stock.

### 3. Products — clean_products

| Column | Business meaning | Analytical use |
|---|---|---|
| product_id | Product identifier | Joining related tables |
| product_name | Product description | Product reporting |
| category | Main product category | Category analysis |
| sub_category | More detailed product classification | Product segmentation |
| unit_cost | Current recorded cost per unit | Inventory valuation and estimated profit |
| unit_price | Current recorded selling price per unit | Estimated sales value |
| supplier_id | Associated supplier | Supplier-product analysis |
| cost_quality_status | Cost quality indicator | Data-quality review |

**Important calculations:**

- Estimated sales value = `quantity × unit_price`
- Estimated gross profit = `quantity × (unit_price - unit_cost)`
- Estimated gross margin = `estimated gross profit / estimated sales value × 100`

These profitability metrics use current product master values and are not verified historical transaction-level profit.

### 4. Purchase Orders — clean_purchase_orders

| Column | Business meaning | Analytical use |
|---|---|---|
| po_id | Purchase-order identifier | Procurement tracking |
| product_id | Product being purchased | Product procurement analysis |
| supplier_id | Supplier fulfilling the order | Supplier performance |
| warehouse_id | Warehouse receiving the order | Warehouse procurement |
| order_date_raw | Original order date | Data-quality traceability |
| expected_delivery_date_raw | Original expected date | Date-quality review |
| actual_delivery_date_raw | Original actual date | Date-quality review |
| order_date | Parsed order date | Procurement timeline |
| expected_delivery_date | Parsed expected delivery date | Delivery planning |
| actual_delivery_date | Parsed actual delivery date | Delivery performance |
| quantity_ordered | Quantity requested from supplier | Procurement volume |
| quantity_received | Parsed received quantity | Fulfillment analysis |
| quantity_received_raw | Original received quantity | Source-value traceability |
| status | Recorded purchase-order status | Order-status analysis |
| received_quantity_quality_status | Received quantity quality indicator | Reliability assessment |

**Important calculations:**

- Potential unreceived quantity = `quantity_ordered - quantity_received`, when both quantities are valid.
- Delivery delay = `actual_delivery_date - expected_delivery_date`, when both dates are available.

Purchase-order status and quantity fields must be interpreted together. A status label alone does not confirm that the full quantity was received.

### 5. Returns — clean_returns

| Column | Business meaning | Analytical use |
|---|---|---|
| return_id | Return record identifier | Return tracking |
| order_id | Related sales order | Order-level return analysis |
| product_id | Returned product | Product return analysis |
| return_date_raw | Original return date | Source traceability |
| return_date | Parsed return date | Return trend analysis |
| reason | Recorded return reason | Return reason analysis |
| quantity | Quantity returned | Return volume |

**Important calculation:**

- Return rate should be calculated using a clearly defined numerator and denominator, such as returned units divided by sold units, with matching product and time periods.

Return records should not automatically be interpreted as unique returned orders because one order may contain multiple return records.

### 6. Sales Orders — clean_sales_orders

| Column | Business meaning | Analytical use |
|---|---|---|
| order_id | Sales-order identifier | Order tracking |
| product_id | Product sold | Product performance |
| warehouse_id | Warehouse associated with the order | Warehouse sales analysis |
| customer_id | Customer identifier | Customer-level analysis |
| order_date_raw | Original order date | Source traceability |
| ship_date_raw | Original shipping date | Date-quality review |
| delivery_date_raw | Original delivery date | Date-quality review |
| order_date | Parsed order date | Sales trend analysis |
| ship_date | Parsed shipping date | Fulfillment analysis |
| delivery_date | Parsed delivery date | Delivery analysis |
| quantity | Units sold | Demand analysis |
| status | Recorded sales-order status | Order-status analysis |

**Important calculations:**

- Units sold = `SUM(quantity)`
- Estimated sales value = `SUM(quantity × unit_price)`
- Delivery duration = `delivery_date - order_date`, where both dates are valid.

### 7. Suppliers — clean_suppliers

| Column | Business meaning | Analytical use |
|---|---|---|
| supplier_id | Supplier identifier | Supplier joins |
| supplier_name | Supplier name | Supplier reporting |
| country | Supplier country | Geographic analysis |
| lead_time_days | Recorded delivery lead time | Procurement planning |
| reliability_score | Recorded supplier reliability measure | Supplier risk assessment |

Supplier reliability scores should be interpreted according to the source dataset's definition. They should not be assumed to represent a percentage unless the source establishes that meaning.

### 8. Warehouses — clean_warehouses

| Column | Business meaning | Analytical use |
|---|---|---|
| warehouse_id | Warehouse identifier | Warehouse joins |
| warehouse_name | Warehouse name | Warehouse reporting |
| location | Warehouse location | Geographic analysis |
| capacity | Recorded warehouse capacity | Capacity comparison |

Capacity should be interpreted using the dataset's unit definition. It should not be assumed to represent cubic metres, pallet positions or another physical unit unless specified by the source.

### 9. Important Business Terms

| Term | Meaning |
|---|---|
| Inventory valuation | Monetary value assigned to available inventory |
| Reorder point | Stock level at which replenishment should be reviewed |
| Safety stock | Buffer inventory maintained against uncertainty |
| Lead time | Time required by a supplier to fulfill an order |
| ABC classification | Classification of inventory by contribution to total value |
| Moving average | Average value over a rolling time period |
| Month-over-month growth | Percentage change compared with the previous month |
| Gross profit | Sales value minus product cost |
| Gross margin | Gross profit expressed as a percentage of sales value |
| Stockout | Situation where required stock is unavailable |
| Replenishment gap | Difference between required stock and available stock, based on the selected business rule |

### 10. Interpretation Guidelines

- Use `inventory_date` to identify the age and relevance of inventory records.
- Use `quantity_received` only when its quality status supports reliable interpretation.
- Use `unit_cost` and `unit_price` as current product master values, not confirmed historical transaction prices.
- Use supplier reliability scores according to their documented source definition.
- Interpret warehouse capacity according to the source's unit definition.
- Align time periods when comparing sales, returns and inventory demand.

---

**Project:** Supply Chain & Inventory Analytics  
**Database:** supply_chain_analytics_clean  
**Documentation:** Data Dictionary