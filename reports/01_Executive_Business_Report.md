# Supply Chain & Inventory Analytics
## Executive Business Performance Report

**Project Type:** SQL-Based Business Analytics  
**Database:** MySQL 8.0+  
**Analytical Database:** `supply_chain_analytics_clean`

---

## 1. Executive Summary

This project analyzes supply chain operations across inventory, procurement, suppliers, sales, returns and warehouse activities.

Using MySQL, seven relational datasets were prepared and analyzed through data quality assessment, exploratory data analysis and advanced SQL techniques.

The analysis focused on identifying inventory inefficiencies, procurement risks, product performance differences and replenishment requirements.

The findings highlight opportunities to improve inventory allocation, purchase-order reliability, supplier monitoring and demand-based replenishment.

The purpose of this report is to translate SQL analysis results into business observations and practical recommendations.

## 2. Business Scope

The analysis covers:

| Business Area | Analytical Focus |
|---|---|
| Inventory | Stock availability, valuation and inventory prioritization |
| Products | Product demand and value contribution |
| Sales | Sales trends and estimated financial performance |
| Suppliers | Supplier delivery performance and risk |
| Procurement | Purchase-order fulfillment and outstanding quantities |
| Returns | Product return patterns |
| Warehouses | Inventory distribution and productivity |
| Replenishment | Stock requirements compared with demand and purchase-order information |

## 3. Key Business Findings

### Finding 1 — Inventory Value Requires Prioritization

ABC inventory classification was used to identify products based on their contribution to total inventory value.

This approach helps distinguish high-value inventory from medium- and lower-value inventory.

**Business implication:**

High-value products deserve closer monitoring because inefficient stock allocation can tie up a larger amount of working capital.

**Recommendation:**

- Apply closer inventory monitoring to high-value products.
- Review purchasing frequency and stock requirements.
- Use demand information alongside inventory value.
- Avoid treating all products with the same inventory-control priority.

### Finding 2 — Sales Performance Requires Trend Monitoring

Monthly sales growth and three-month moving-average analysis were performed.

These techniques help distinguish individual monthly changes from broader sales trends.

**Business implication:**

Management can use sales trends to identify changing demand patterns and support purchasing decisions.

**Recommendation:**

- Monitor monthly sales performance.
- Compare current performance with previous periods.
- Use moving averages to reduce the effect of short-term fluctuations.
- Consider the limited observation period before treating trends as long-term patterns.

### Finding 3 — Supplier Performance Presents Procurement Risk

Supplier risk analysis considered recorded reliability scores, lead times and delivery-date differences.

The analysis classified suppliers using defined risk thresholds.

**Business implication:**

Suppliers with weak reliability indicators or repeated late deliveries may create uncertainty in procurement planning.

**Recommendation:**

- Monitor late-delivery rates.
- Review suppliers classified as high risk.
- Compare delivery performance with supplier reliability information.
- Evaluate alternative suppliers for critical products where commercially appropriate.

### Finding 4 — Inventory and Demand May Not Always Be Aligned

Inventory and demand analysis identified product and warehouse combinations requiring closer review.

Some products showed substantial inventory relative to recent sales activity.

**Business implication:**

Stock that is not aligned with demand may tie up working capital and increase storage exposure.

**Recommendation:**

- Review products with high inventory cover.
- Reduce unnecessary future purchasing where demand does not justify additional stock.
- Consider stock transfers where another warehouse has stronger demand.
- Investigate products with no recent demand before making purchasing decisions.

### Finding 5 — Category Performance Is Different

The category analysis showed differences in estimated gross margin.

| Category | Estimated Gross Margin |
|---|---:|
| Electronics | 34.03% |
| Grocery | 28.93% |

Electronics also showed the strongest indicative productivity, while Apparel was identified as the weakest in the category productivity analysis.

**Business implication:**

Product categories may require different purchasing, pricing and inventory strategies.

**Recommendation:**

- Investigate product-level performance within weaker categories.
- Consider both sales volume and estimated margin.
- Review operating costs before making investment decisions.
- Avoid increasing purchases based only on revenue.

**Financial qualification:** These gross-margin figures are estimates calculated using current product master prices and costs against historical sales. They are not audited historical margins.

### Finding 6 — Warehouse Performance Requires Investigation

The warehouse analysis indicated that Bengaluru showed the strongest inventory productivity, while Mumbai showed the weakest.

**Business implication:**

Differences in warehouse performance may indicate opportunities to improve inventory allocation and stock utilization.

**Recommendation:**

- Compare stock levels against local demand.
- Investigate differences in inventory movement.
- Review warehouse-level product availability.
- Evaluate stock transfers only after considering demand, fulfillment requirements and transportation costs.

These results identify areas for investigation; they do not independently prove the operational reasons behind the differences.

### Finding 7 — Replenishment Decisions Require Reliable Data

The purchase-planning analysis evaluated:

- Stock on hand.
- Reorder points.
- Safety stock.
- Recent demand.
- Estimated days of stock.
- Gross replenishment gaps.
- Potential purchase-order coverage.
- Inventory record age.
- Purchase-order reconciliation requirements.

The final Q9 result identified product-warehouse records requiring inventory review and purchase-order reconciliation.

For example, the result for P0029 at WH04 showed zero stock, a reorder point of 213 units, a gross replenishment gap of 213 units and an inventory record age of 96 days.

**Business implication:**

A replenishment decision based on old inventory records or unverified purchase-order information may result in incorrect purchasing quantities.

**Recommendation:**

- Refresh inventory information before purchasing.
- Confirm outstanding purchase-order quantities.
- Consider recent demand and safety stock.
- Prioritize genuine stock shortages.
- Investigate products with no recent demand before replenishing.

## 4. Consolidated Management Recommendations

| Priority Area | Recommended Management Action | Expected Direction |
|---|---|---|
| Inventory control | Prioritize high-value and slow-moving products | Better working-capital utilization |
| Demand planning | Use sales trends and demand signals | Better purchasing decisions |
| Supplier management | Monitor delivery reliability and risk | Improved procurement visibility |
| Purchase orders | Reconcile ordered and received quantities | More reliable incoming-supply information |
| Category performance | Review product-level margins and demand | Better category decisions |
| Warehouse operations | Investigate inventory allocation differences | Improved stock distribution |
| Replenishment | Use fresh inventory and verified PO information | Reduced replenishment errors |

## 5. Data Reliability and Analytical Limitations

The business findings must be interpreted in light of the following limitations.

### Inventory Freshness

Inventory records contain snapshots from different dates. A stock quantity from an older snapshot should not automatically be interpreted as current physical stock.

### Purchase-Order Reliability

The original received-quantity values required special investigation. All 1,800 cleaned `quantity_received` values were NULL, despite 1,792 source values appearing numeric and 8 being missing.

Consequently, received quantities could not be treated as reliable confirmed incoming supply in the replenishment analysis.

### Limited Recent Demand

The 90-day demand window contained relatively few sales records across the dataset. Demand and inventory-cover calculations should therefore be treated cautiously.

### Estimated Profitability

Current product master prices and costs were used against historical sales quantities. These calculations do not represent verified historical transaction-level profitability.

### Referential Integrity

The source data contained unmatched product and sales-order references. Such records can be excluded from inner-join analysis, potentially affecting the population represented in individual results.

### Warehouse Comparability

Warehouse productivity differences indicate areas for investigation but do not independently establish differences in operational efficiency.

## 6. Expected Business Benefits

If the recommendations are investigated and implemented successfully, the organization may improve:

- Inventory utilization.
- Replenishment accuracy.
- Procurement visibility.
- Supplier performance monitoring.
- Product-level decision-making.
- Warehouse stock allocation.
- Data reliability for operational planning.

These are potential benefits, not measured savings from this project.

## 7. Conclusion

The project demonstrates how SQL can be used to investigate supply chain operations and support business decision-making.

By combining relational data preparation, data quality assessment, exploratory analysis and advanced SQL techniques, the analysis identifies operational risks and improvement opportunities across inventory, procurement, suppliers, sales and warehouses.

The central business takeaway is that effective supply chain planning requires more than knowing how much stock exists. Decisions should also consider product demand, inventory freshness, supplier reliability and the accuracy of incoming purchase-order information.

**This report is based on the completed SQL analyses and their documented limitations.**