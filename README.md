# Supply Chain & Inventory Analytics | SQL Portfolio Project

## 1. Project Overview

This project focuses on analyzing supply chain and inventory operations using **MySQL 8.0+**.

The objective is to transform relational operational data into meaningful business insights by analyzing inventory levels, product demand, supplier performance, purchase orders, sales, returns and warehouse operations.

The project follows a structured SQL workflow covering database preparation, data quality assessment, data cleaning, exploratory data analysis and advanced business analysis.

Rather than focusing only on writing SQL queries, the project demonstrates how SQL can support operational decision-making and identify opportunities to improve inventory management, procurement efficiency and business performance.

## 2. Business Objectives

The project aims to answer important business questions:

- Which products contribute the most to inventory value?
- How is sales performance changing over time?
- Which suppliers present potential delivery risks?
- Which products require inventory replenishment?
- Which products contribute most to overall demand?
- Where are purchase-order fulfillment gaps occurring?
- Which products have comparatively higher return rates?
- How is inventory distributed across warehouses?
- How can inventory and procurement decisions be improved using demand and purchase-order information?

## 3. Technology Stack

| Technology | Purpose |
|---|---|
| MySQL 8.0+ | Database management and SQL analysis |
| MySQL Workbench | SQL development and query execution |
| SQL | Data preparation, validation, EDA and business analysis |
| Git & GitHub | Version control and project publication |
| Markdown | Project documentation |

## 4. Dataset Overview

The project uses a relational supply chain dataset containing seven operational tables.

| Table | Records | Description |
|---|---:|---|
| Inventory | 10,600 | Product stock and warehouse inventory records |
| Products | 77 | Product details, categories and pricing information |
| Purchase Orders | 1,800 | Procurement and supplier order records |
| Returns | 295 | Product return transactions |
| Sales Orders | 5,719 | Customer sales transactions |
| Suppliers | 12 | Supplier information |
| Warehouses | 5 | Warehouse information |

The cleaned tables are stored in the analytical database:

` supply_chain_analytics_clean `

The project uses a staging-to-clean analytical workflow to separate imported data from the tables used for analysis.

## 5. Project Workflow

### Phase 1 — Database Setup and Architecture

- Created the MySQL database environment.
- Imported the source datasets.
- Organized the data into staging tables.
- Examined table structures and relationships.
- Identified primary-key and foreign-key relationships.

### Phase 2 — Data Quality Assessment

Performed checks to identify:

- Missing and NULL values.
- Duplicate records.
- Invalid and inconsistent values.
- Referential integrity issues.
- Business-rule violations.
- Unmatched records between related tables.

### Phase 3 — Data Cleaning

- Prepared cleaned analytical tables.
- Addressed identified data quality issues.
- Standardized relevant fields.
- Preserved a separation between staging and cleaned datasets.

### Phase 4 — Exploratory Data Analysis

Analyzed the operational data to understand:

- Inventory distribution.
- Product and category performance.
- Sales patterns.
- Supplier activity.
- Purchase-order behavior.
- Warehouse-level stock distribution.

### Phase 5 — Advanced SQL Analysis

Developed business-focused queries using advanced SQL techniques.

| Analysis | Business purpose |
|---|---|
| ABC Inventory Classification | Identify high-value inventory using Pareto analysis |
| Month-over-Month Sales Growth | Understand changes in sales performance |
| Three-Month Moving Average | Identify broader sales trends |
| Supplier Risk Classification | Evaluate supplier delivery risks |
| Inventory Reorder Priority | Identify products requiring replenishment |
| Product Demand Contribution | Classify products based on demand contribution |
| Purchase Order Fulfillment Gap | Analyze ordered versus received quantities |
| Return Rate by Product | Identify products with comparatively high return rates |
| Warehouse Stock Distribution | Understand inventory allocation across warehouses |
| Purchase Planning and Replenishment Efficiency | Evaluate stock requirements against demand and purchase-order information |

## 6. SQL Skills Demonstrated

### Data Retrieval and Transformation
- SELECT statements
- WHERE and HAVING
- GROUP BY and ORDER BY
- CASE expressions
- NULL handling using COALESCE and NULLIF

### Relational SQL
- INNER JOIN
- LEFT JOIN
- Multiple-table joins
- Subqueries
- Common Table Expressions (CTEs)

### Advanced SQL
- Window functions
- ROW_NUMBER()
- RANK() and ranking logic
- LAG()
- Running totals
- Cumulative percentages
- Moving averages
- Conditional aggregations

### Analytical Techniques
- ABC/Pareto classification
- Trend analysis
- Supplier risk classification
- Demand segmentation
- Inventory prioritization
- Replenishment gap analysis
- Return-rate analysis

## 7. Key Business Insights

The analysis identified several areas requiring management attention:

1. **Inventory Optimization:** Some product and warehouse combinations require closer review because available stock may not align with recent demand.

2. **Procurement Reliability:** Purchase-order records require reconciliation before outstanding quantities can be treated as confirmed incoming supply.

3. **Supplier Monitoring:** Supplier delivery performance and procurement exposure should be monitored to reduce potential supply risks.

4. **Category Performance:** Estimated profitability and productivity differ across categories, indicating a need for category-specific purchasing and inventory strategies.

5. **Warehouse Operations:** Differences in warehouse inventory productivity provide opportunities to investigate stock allocation and operational performance.

6. **Replenishment Planning:** Inventory freshness, recent demand, safety stock and purchase-order reliability should all be considered before making purchasing decisions.

Refer to the Business Insights report in `Sql/07_business_insights/` for the detailed findings and recommendations.

## 8. Data Limitations and Assumptions

The analysis has several important limitations:

- Inventory records contain snapshots from different dates, so inventory freshness must be considered.
- Purchase-order quantities and delivery statuses require reconciliation before being interpreted as confirmed incoming stock.
- Recent sales demand is limited in parts of the dataset, which affects demand-based conclusions.
- Estimated profitability uses current product master prices and costs against historical sales; it should not be interpreted as actual historical profit.
- Warehouse productivity differences indicate areas for investigation but do not independently establish their underlying causes.

These limitations are considered when interpreting the analytical results and developing business recommendations.

## 9. Project Structure

```text
sql project/
│
├── Sql/
│   ├── 01_database_setup/
│   ├── 02_data_quality/
│   ├── 03_data_cleaning/
│   ├── 04_exploratory_data_analysis/
│   ├── 06_advanced_analysis/
│   └── 07_business_insights/
│
├── data/
│
├── documentation/
│
├── reports/
│
└── README.md
```

## 10. Business Value

This project demonstrates how SQL can be applied to real-world business problems rather than being limited to basic data retrieval.

The analysis supports better understanding of:

- Inventory utilization and replenishment.
- Procurement and supplier reliability.
- Product and category performance.
- Warehouse inventory distribution.
- Data quality and analytical reliability.

The findings provide a foundation for management to investigate operational inefficiencies and make more informed supply chain decisions.

## 11. Conclusion

The Supply Chain & Inventory Analytics project demonstrates an end-to-end SQL analytical workflow, from relational data preparation and quality assessment to advanced business analysis.

It showcases practical use of MySQL, relational joins, CTEs, window functions, analytical aggregations and business-oriented SQL techniques.

The primary focus is to demonstrate the ability to work with structured business data, investigate operational problems, interpret analytical results and communicate meaningful recommendations.

---

**Project Domain:** Supply Chain & Inventory Analytics  
**Primary Technology:** MySQL 8.0+  
**Project Type:** SQL-Based Data Analytics Portfolio Project