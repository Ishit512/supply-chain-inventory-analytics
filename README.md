# Supply Chain & Inventory Analytics | SQL Portfolio Project

## 1. Project Overview

This project demonstrates an end-to-end **Supply Chain and Inventory Analytics workflow using MySQL 8.0+**, focused on identifying operational inefficiencies and supporting data-driven business decisions.

The analysis uses seven related operational datasets covering inventory, products, purchase orders, sales, returns, suppliers and warehouses.

The primary objective is to understand how inventory, procurement and demand interact, identify areas of operational risk, and evaluate opportunities to improve inventory utilization, purchasing efficiency and supply chain performance.

Rather than focusing only on SQL query development, this project emphasizes the application of SQL to practical business problems, analytical reasoning, data quality assessment and evidence-based recommendations.

## 2. Business Objectives

The analysis addresses the following business questions:

- Which products contribute the most to inventory value?
- How is sales performance changing over time?
- Which suppliers present potential delivery risks?
- Which products require inventory replenishment?
- Which products contribute most to overall demand?
- Where are purchase-order fulfillment gaps occurring?
- Which products have comparatively higher return rates?
- How is inventory distributed across warehouses?
- How can inventory and procurement decisions be improved using demand and purchase-order information?

The broader business objective is to balance current operational efficiency with future inventory availability and business growth.

## 3. Technology Stack

| Technology | Application |
|---|---|
| MySQL 8.0+ | Relational database management and SQL analysis |
| MySQL Workbench | Database exploration and query execution |
| SQL | Data validation, transformation, EDA and business analysis |
| Git | Version control |
| GitHub | Source code management and project publication |
| Markdown | Technical and business documentation |

## 4. Dataset Overview

The project uses seven related operational datasets.

| Dataset | Records | Description |
|---|---:|---|
| Inventory | 10,600 | Product stock and warehouse inventory records |
| Products | 77 | Product details, categories and pricing information |
| Purchase Orders | 1,800 | Procurement and supplier order records |
| Returns | 295 | Product return transactions |
| Sales Orders | 5,719 | Customer sales transactions |
| Suppliers | 12 | Supplier information |
| Warehouses | 5 | Warehouse information |
| **Total** | **28,508** | **Seven operational datasets** |

The cleaned analytical tables are stored in the MySQL database:

`supply_chain_analytics_clean`

A staging-to-clean analytical workflow separates imported source data from the tables used for business analysis.

## 5. Analytical Workflow

The project follows a structured SQL workflow.

### Phase 1 — Database Setup and Architecture

- Created the MySQL database environment.
- Imported the seven source datasets.
- Organized imported records into staging tables.
- Examined table structures and relationships.
- Investigated primary-key and foreign-key relationships.

### Phase 2 — Data Quality Assessment

Performed systematic checks to identify:

- Missing and NULL values.
- Duplicate records.
- Invalid and inconsistent values.
- Referential integrity issues.
- Business-rule violations.
- Unmatched records between related tables.
- Date-related anomalies.

### Phase 3 — Data Cleaning and Analytical Preparation

- Prepared cleaned analytical tables.
- Addressed identified data quality issues.
- Standardized relevant fields.
- Maintained separation between staging and cleaned datasets.

### Phase 4 — Exploratory Data Analysis

Explored the operational data to understand:

- Inventory distribution and stock levels.
- Product and category performance.
- Sales and demand patterns.
- Supplier activity.
- Purchase-order behavior.
- Warehouse-level inventory distribution.

### Phase 5 — Business and Advanced SQL Analysis

Developed business-focused analytical queries to investigate operational performance and support decision-making.

| Analysis | Business Objective |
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
- Conditional aggregations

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
- Multi-stage CTE-based analytical queries

### Business Analytics Techniques

- ABC/Pareto classification
- Sales trend analysis
- Supplier risk classification
- Demand segmentation
- Inventory prioritization
- Replenishment gap analysis
- Return-rate analysis
- Inventory and procurement alignment

## 7. Key Business Insights

The analysis identified several operational areas requiring management attention.

**1. Inventory Optimization**

Product and warehouse combinations require closer review where available inventory may not align with recent demand. Inventory age, stock levels and demand should be considered together when evaluating inventory efficiency.

**2. Procurement Reliability**

Purchase-order records require reconciliation before outstanding quantities can be treated as confirmed incoming supply. Procurement decisions should account for delivery status and incomplete or unverified records.

**3. Supplier Performance and Risk**

Supplier delivery performance and procurement exposure should be monitored to identify potential supply risks and improve purchasing reliability.

**4. Category Performance**

Estimated profitability and inventory productivity differ across categories, indicating opportunities for category-specific purchasing and inventory strategies.

**5. Warehouse Operations**

Differences in warehouse inventory productivity provide opportunities to investigate stock allocation and operational performance.

**6. Replenishment Planning**

Inventory freshness, recent demand, reorder requirements, safety stock and purchase-order reliability should be considered together before making replenishment decisions.

For detailed findings, supporting SQL evidence and recommendations, refer to:

- [Executive Business Report](reports/01_Executive_Business_Report.md)
- [SQL Analysis Evidence Register](reports/02_SQL_Analysis_Evidence_Register.md)
- [Detailed Business Insights](Sql/07_business_insights/Supply_Chain_Business_Insights.md)

## 8. Data Limitations and Analytical Assumptions

The analysis considers several important limitations:

- Inventory records contain snapshots from different dates, so inventory freshness must be considered.
- Purchase-order quantities and delivery statuses require reconciliation before being interpreted as confirmed incoming stock.
- Recent sales demand is limited in parts of the dataset, which affects demand-based conclusions.
- Estimated profitability uses current product master prices and costs against historical sales; it should not be interpreted as actual historical profit.
- Warehouse productivity differences indicate areas for investigation but do not independently establish their underlying causes.

These limitations are important when interpreting analytical results and developing business recommendations.

The project distinguishes between directly observed data, calculated estimates and operational assumptions to avoid overstating business conclusions.

## 9. Project Structure

```text
supply-chain-inventory-analytics/
│
├── Sql/
│   │
│   ├── 01_database_setup/
│   │   └── Database creation and setup queries
│   │
│   ├── 02_data_quality/
│   │   └── Primary-key, relationship and data quality checks
│   │
│   ├── 03_data_cleaning/
│   │   └── Clean analytical table preparation
│   │
│   ├── 04_exploratory_data_analysis/
│   │   └── Inventory, sales and supply chain EDA
│   │
│   ├── 05_business_analysis/
│   │   └── Business question-based SQL analysis
│   │
│   ├── 06_advanced_analysis/
│   │   └── Advanced supply chain analysis
│   │
│   └── 07_business_insights/
│       └── Supply_Chain_Business_Insights.md
│
├── data/
│   ├── inventory_clean.csv
│   ├── products_clean.csv
│   ├── purchase_orders_clean.csv
│   ├── returns_clean.csv
│   ├── sales_orders_clean.csv
│   ├── suppliers_clean.csv
│   └── warehouses_clean.csv
│
├── documentation/
│   ├── database_schema.md
│   ├── data_dictionary.md
│   └── data_quality_and_cleaning.md
│
├── reports/
│   ├── 01_Executive_Business_Report.md
│   └── 02_SQL_Analysis_Evidence_Register.md
│
├── .gitignore
└── README.md
```

## 10. Business Value

This project demonstrates how SQL can be applied to operational business problems rather than being limited to basic data retrieval.

The analytical work supports better understanding of:

- Inventory utilization and replenishment requirements.
- Procurement efficiency and supplier reliability.
- Product and category performance.
- Warehouse inventory distribution.
- Data quality and analytical reliability.
- The relationship between demand, available stock and incoming supply.

The findings provide a foundation for management to investigate operational inefficiencies, evaluate purchasing decisions and make more informed supply chain decisions.

## 11. Conclusion

The Supply Chain & Inventory Analytics project demonstrates a structured SQL-based analytical workflow, from relational data preparation and quality assessment to exploratory analysis and advanced business investigation.

It showcases practical application of MySQL, relational joins, CTEs, window functions, analytical aggregations and business-oriented SQL techniques.

The primary focus is to demonstrate the ability to work with structured operational data, investigate business problems, interpret analytical results and communicate meaningful recommendations.

---

**Project Domain:** Supply Chain & Inventory Analytics  
**Primary Technology:** MySQL 8.0+  
**Project Type:** SQL-Based Data Analytics Portfolio Project  
**Version Control:** Git and GitHub
