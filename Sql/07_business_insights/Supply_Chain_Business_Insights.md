# Supply Chain & Inventory Analytics
## Business Insights and Recommendations

### 1. Executive Summary

This project analyzes supply chain operations using SQL across inventory, products, suppliers, purchase orders, sales, returns and warehouses.

The analysis focuses on identifying opportunities to improve inventory management, procurement efficiency, product profitability and warehouse operations.

The findings highlight potential inventory imbalances, supplier and purchase-order data reliability concerns, differences in category performance and opportunities to improve replenishment planning.

### 2. Key Business Findings

**Finding 1: Inventory Management**

Some products have high inventory levels despite limited recent demand.

**Business impact:** Excess inventory may block working capital, increase storage costs and create the risk of unsold stock.

**Recommendation:**
- Review slow-moving products regularly.
- Reduce unnecessary replenishment.
- Consider stock transfers where another warehouse has stronger demand.
- Use demand trends when deciding future purchases.

**Finding 2: Procurement and Purchase Orders**

The analysis identified purchase-order records requiring reconciliation. Some quantities and delivery statuses could not be confidently treated as confirmed incoming inventory.

**Business impact:** Incorrect purchase-order information can lead to over-ordering or stock shortages.

**Recommendation:**
- Reconcile ordered and received quantities.
- Verify outstanding purchase orders.
- Improve purchase-order status updates.
- Confirm incoming quantities before making replenishment decisions.

**Finding 3: Supplier Performance**

Supplier analysis identified differences in procurement spending and delivery performance.

**Business impact:** Supplier delays or excessive dependence on particular suppliers may create procurement risks.

**Recommendation:**
- Monitor supplier delivery performance.
- Review suppliers with recurring delivery issues.
- Compare supplier reliability and purchasing costs.
- Consider alternative suppliers for critical products where appropriate.

**Finding 4: Category Performance and Profitability**

The analysis showed differences in estimated profitability and productivity across product categories. Electronics recorded the strongest estimated gross margin at approximately 34.03%, while Grocery recorded approximately 28.93%.

Electronics also showed the strongest indicative productivity, while Apparel was weakest.

**Business impact:** Different categories may require different pricing, purchasing and inventory strategies.

**Recommendation:**
- Prioritize detailed product-level profitability reviews.
- Investigate weaker-performing categories.
- Avoid increasing purchases based on revenue alone.
- Consider both demand and estimated margins before making investment decisions.

**Finding 5: Warehouse Performance**

The analysis indicated that Bengaluru performed strongest on inventory productivity, while Mumbai was weakest.

**Business impact:** Differences between warehouses may indicate opportunities to improve inventory allocation and operational efficiency.

**Recommendation:**
- Compare stock movement and sales demand across warehouses.
- Investigate the reasons behind productivity differences.
- Review opportunities for inter-warehouse stock transfers.
- Avoid reallocating inventory without checking local demand.

**Finding 6: Replenishment Planning**

The replenishment analysis identified products requiring stock review, stale inventory records and purchase-order reconciliation.

**Business impact:** Replenishment decisions based on outdated inventory or unverified purchase orders may result in incorrect purchasing quantities.

**Recommendation:**
- Use recent inventory records.
- Consider recent demand and safety stock.
- Verify incoming purchase orders.
- Prioritize products with genuine stock shortages and reliable demand signals.

### 3. Overall Business Recommendations

Based on the combined analysis, the organization should focus on:

1. Improving inventory allocation across warehouses.
2. Reducing unnecessary purchases for slow-moving products.
3. Improving purchase-order data accuracy.
4. Monitoring supplier delivery performance.
5. Reviewing category-level profitability before increasing investment.
6. Establishing demand-based replenishment planning.
7. Improving inventory record freshness and reliability.

### 4. Data and Analysis Limitations

The findings should be interpreted with the following limitations:

- Some inventory records are older than others.
- Purchase-order quantities and statuses require reconciliation.
- Recent sales demand is limited in parts of the dataset.
- Profitability is estimated using current product master prices and costs against historical sales, not historical transaction-level costs.
- Warehouse productivity differences indicate areas for investigation but do not independently prove operational efficiency.

### 5. Expected Business Benefits

If the recommendations are implemented and their results are measured, the organization may improve:

- Working capital utilization.
- Inventory availability.
- Procurement accuracy.
- Supplier reliability.
- Warehouse inventory allocation.
- Product profitability decisions.
- Replenishment planning.

These are potential benefits, not measured savings from this analysis.

### 6. Conclusion

This project demonstrates how SQL can be used beyond basic reporting to investigate supply chain operations and support business decisions.

By analyzing inventory, sales, suppliers, purchase orders, returns and warehouses, the project identifies operational risks and improvement opportunities.

The analysis combines SQL-based data preparation, data quality assessment, exploratory analysis and advanced business queries to turn relational data into actionable business findings.