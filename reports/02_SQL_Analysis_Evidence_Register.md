# SQL Analysis Evidence Register
## Supply Chain & Inventory Analytics

### 1. Purpose

This document records the major SQL analyses performed in the project.

It connects each business question with the SQL methods used, the expected analytical output and its business interpretation.

The register is intended to provide technical traceability between SQL scripts and the Executive Business Report.

### 2. Analytical Environment

| Attribute | Details |
|---|---|
| Database | MySQL |
| Version | MySQL 8.0+ |
| Analytical database | supply_chain_analytics_clean |
| Analytical tables | 7 |
| Main SQL analysis file | 09_advanced_supply_chain_analysis.sql |
| EDA SQL file | 08_supply_chain_eda.sql |

### 3. Advanced Business Analysis Register

#### Analysis 1 — ABC Inventory Classification

**Business question:** Which products contribute most to total inventory value?

**SQL techniques:**
- Common Table Expressions.
- ROW_NUMBER().
- SUM() OVER().
- Cumulative percentage calculations.
- CASE expressions.

**Analytical approach:**

The latest inventory record was identified for each product and warehouse. Inventory cost value was calculated using stock quantity and unit cost. Products were ranked by value contribution and classified into A, B and C groups.

**Business use:**

Helps management prioritize inventory monitoring based on value contribution.

**Interpretation limitation:**

Inventory valuation uses the latest available record per product and warehouse. Snapshot freshness must be considered.

#### Analysis 2 — Month-over-Month Sales Growth

**Business question:** How does estimated sales value change from month to month?

**SQL techniques:**
- GROUP BY.
- DATE_FORMAT().
- LAG().
- NULLIF().
- Percentage calculations.

**Analytical approach:**

Monthly estimated sales values were calculated and compared with the previous month.

**Business use:**

Helps identify periods of sales growth or decline.

**Interpretation limitation:**

Monthly results depend on the available sales observation period and current product master prices.

#### Analysis 3 — Three-Month Moving Average

**Business question:** What is the broader sales trend after reducing the effect of individual monthly fluctuations?

**SQL techniques:**
- CTEs.
- AVG() OVER().
- ROWS BETWEEN.
- ORDER BY within window functions.

**Analytical approach:**

A rolling three-month average was calculated using monthly sales values.

**Business use:**

Provides a smoother view of sales trends for planning and performance monitoring.

**Interpretation limitation:**

A moving average based on a limited number of observed months should not be treated as a reliable long-term forecast.

#### Analysis 4 — Supplier Risk Classification

**Business question:** Which suppliers may require additional performance monitoring?

**SQL techniques:**
- LEFT JOIN.
- GROUP BY.
- COUNT().
- SUM(CASE WHEN).
- AVG().
- DATEDIFF().
- CASE expressions.

**Analytical approach:**

Supplier reliability scores, lead times, purchase-order counts, late deliveries and delivery-date variance were used to assign supplier risk categories.

**Business use:**

Helps identify suppliers that may create procurement risks.

**Interpretation limitation:**

Supplier risk classifications depend on the available order and delivery-date records and the thresholds defined in the SQL logic.

#### Analysis 5 — Inventory Reorder Priority

**Business question:** Which products require inventory replenishment?

**SQL techniques:**
- CTEs.
- ROW_NUMBER().
- CASE expressions.
- Conditional logic.
- Product and warehouse joins.

**Analytical approach:**

Latest inventory records were compared with reorder points and safety stock to classify inventory conditions.

**Business use:**

Helps prioritize stock-shortage reviews.

**Interpretation limitation:**

An inventory snapshot may not represent current physical stock.

#### Analysis 6 — Product Demand Contribution

**Business question:** Which products contribute most to observed sales demand?

**SQL techniques:**
- Aggregations.
- Window functions.
- Ranking.
- Cumulative contribution analysis.
- CASE expressions.

**Business use:**

Supports product segmentation and demand-priority decisions.

**Interpretation limitation:**

Demand contribution is based on the observed dataset and does not independently predict future demand.

#### Analysis 7 — Purchase-Order Fulfillment Gap

**Business question:** How do ordered quantities compare with recorded received quantities and delivery information?

**SQL techniques:**
- CTEs.
- Conditional aggregation.
- CASE expressions.
- Date calculations.
- NULL handling.

**Business use:**

Helps identify purchase-order records requiring reconciliation.

**Interpretation limitation:**

The cleaned received-quantity field was NULL across all 1,800 purchase-order records. Therefore, received quantities could not be relied upon as confirmed supply.

#### Analysis 8 — Product Return Rate

**Business question:** Which products have comparatively high return activity?

**SQL techniques:**
- JOIN.
- GROUP BY.
- Aggregations.
- NULLIF().
- Percentage calculations.

**Business use:**

Helps identify products that may require quality or customer-experience investigation.

**Interpretation limitation:**

Return rates depend on the chosen numerator and denominator, matched time periods and the completeness of product and order references.

#### Analysis 9 — Warehouse Stock Distribution

**Business question:** How is inventory distributed across warehouses, and where are stock imbalances visible?

**SQL techniques:**
- CTEs.
- ROW_NUMBER().
- LEFT JOIN.
- SUM().
- GROUP BY.
- Conditional aggregation.

**Business use:**

Helps compare warehouse stock levels and investigate possible inventory-allocation improvements.

**Interpretation limitation:**

Warehouse-level stock differences do not independently establish operational efficiency or the reasons behind those differences.

#### Analysis 10 — Purchase Planning and Replenishment Efficiency

**Business question:** Which product-warehouse combinations require replenishment review after considering stock, demand and purchase-order information?

**SQL techniques:**
- Multiple CTEs.
- Window functions.
- Aggregations.
- Conditional calculations.
- Inventory-age calculations.
- Demand-based stock-cover calculations.
- CASE-based prioritization.

**Analytical approach:**

The final analysis combined inventory information, recent demand, reorder requirements and purchase-order coverage indicators.

**Important output fields included:**

- inventory_age_days
- stock_on_hand
- reorder_point
- safety_stock
- units_sold_90_days
- average_daily_demand
- estimated_days_of_stock
- gross_replenishment_gap
- potential_future_po_units
- overdue_or_undated_po_units
- delivered_but_incomplete_units
- unverified_po_records
- replenishment_priority
- po_coverage_assessment

**Business use:**

Supports inventory review and replenishment planning while highlighting records requiring further reconciliation.

**Interpretation limitation:**

Inventory freshness, sparse recent demand and unreliable received-quantity data restrict how confidently the calculated replenishment requirements can be treated as purchasing instructions.

### 4. SQL Techniques Demonstrated

| SQL concept | Application |
|---|---|
| INNER JOIN | Combining related transactional and master tables |
| LEFT JOIN | Retaining unmatched parent records in analysis |
| CTEs | Structuring multi-stage analytical queries |
| ROW_NUMBER() | Selecting the latest inventory record |
| RANK() | Ranking products or suppliers |
| LAG() | Comparing current and previous monthly values |
| SUM() OVER() | Calculating cumulative contributions |
| AVG() OVER() | Calculating moving averages |
| CASE | Building business classifications |
| Conditional aggregation | Counting records based on business conditions |
| DATEDIFF() | Measuring delivery and inventory age |
| NULLIF() | Preventing division-by-zero errors |
| COALESCE() | Handling NULL values where appropriate |

### 5. Key Analytical Assumptions

1. Product unit cost and unit price represent current master values unless historical prices are available.
2. Inventory analysis uses the latest available snapshot within each product-warehouse combination.
3. Purchase-order quantities require quality checks before they can be interpreted as confirmed incoming supply.
4. Sales and return comparisons must use consistent time periods and matching product populations.
5. Business classifications such as supplier risk and ABC groups depend on explicitly defined SQL thresholds.
6. Missing and unmatched records should be considered when interpreting joined results.

### 6. Technical Evidence and Source Files

| Source file | Purpose |
|---|---|
| 08_supply_chain_eda.sql | Exploratory analysis and business overview |
| 09_advanced_supply_chain_analysis.sql | Advanced SQL business analysis |
| create_cleaned_tables.sql | Creates the seven cleaned analytical tables |
| consolidate_validation_script.sql | Consolidated data-quality validation |
| foreign_key_validation.sql | Referential-integrity investigation |

Refer to the SQL folder for the complete query implementations.

### 7. Final Technical Summary

The project demonstrates practical use of MySQL for relational data analysis and business problem investigation.

The SQL work includes data preparation, quality checks, exploratory analysis, window functions, ranking, trend analysis, conditional aggregation and multi-stage replenishment analysis.

The results are interpreted with attention to source-data limitations, ensuring that analytical estimates are not presented as verified financial or operational facts.

**Project:** Supply Chain & Inventory Analytics  
**Primary Skill Demonstrated:** SQL-Based Data Analytics  
**Database:** MySQL 8.0+