
USE supply_chain_analytics_clean;

-- Business Question:
-- Which suppliers have the highest purchasing spend
-- and how much of that spend is linked to late deliveries?

SELECT
    sp.supplier_id,
    sp.supplier_name,

    COUNT(po.po_id) AS total_purchase_orders,

    SUM(po.quantity_ordered) AS total_units_ordered,

    ROUND(
        SUM(po.quantity_ordered * p.unit_cost), 2
    ) AS total_ordered_value,

    SUM(
        CASE
            WHEN po.actual_delivery_date IS NOT NULL
             AND po.expected_delivery_date IS NOT NULL
             AND po.actual_delivery_date > po.expected_delivery_date
            THEN 1
            ELSE 0
        END
    ) AS late_deliveries,

    ROUND(
        100.0 * SUM(
            CASE
                WHEN po.actual_delivery_date IS NOT NULL
                 AND po.expected_delivery_date IS NOT NULL
                 AND po.actual_delivery_date > po.expected_delivery_date
                THEN 1
                ELSE 0
            END
        )
        / NULLIF(
            SUM(
                CASE
                    WHEN po.actual_delivery_date IS NOT NULL
                     AND po.expected_delivery_date IS NOT NULL
                    THEN 1
                    ELSE 0
                END
            ), 0
        ), 2
    ) AS late_delivery_rate_pct,

    ROUND(
        SUM(
            CASE
                WHEN po.actual_delivery_date IS NOT NULL
                 AND po.expected_delivery_date IS NOT NULL
                 AND po.actual_delivery_date > po.expected_delivery_date
                THEN po.quantity_ordered * p.unit_cost
                ELSE 0
            END
        ), 2
    ) AS late_delivery_order_value,

    SUM(
        CASE
            WHEN po.actual_delivery_date IS NULL
            THEN 1
            ELSE 0
        END
    ) AS pending_deliveries

FROM clean_suppliers sp

LEFT JOIN clean_purchase_orders po
    ON sp.supplier_id = po.supplier_id

LEFT JOIN clean_products p
    ON po.product_id = p.product_id

GROUP BY
    sp.supplier_id,
    sp.supplier_name

ORDER BY
    late_delivery_order_value DESC,
    total_ordered_value DESC;



USE supply_chain_analytics_clean;

-- Business Question:
-- Is procurement spend concentrated among a few suppliers?

WITH supplier_spend AS
(
    SELECT
        sp.supplier_id,
        sp.supplier_name,

        ROUND(
            SUM(po.quantity_ordered * p.unit_cost), 2
        ) AS total_purchase_value

    FROM clean_suppliers sp

    LEFT JOIN clean_purchase_orders po
        ON sp.supplier_id = po.supplier_id

    LEFT JOIN clean_products p
        ON po.product_id = p.product_id

    GROUP BY
        sp.supplier_id,
        sp.supplier_name
),

supplier_contribution AS
(
    SELECT
        supplier_id,
        supplier_name,
        total_purchase_value,

        ROUND(
            100.0 * total_purchase_value
            / SUM(total_purchase_value) OVER (), 2
        ) AS spend_contribution_pct,

        ROUND(
            100.0 * SUM(total_purchase_value) OVER (
                ORDER BY total_purchase_value DESC
                ROWS BETWEEN UNBOUNDED PRECEDING
                AND CURRENT ROW
            )
            / SUM(total_purchase_value) OVER (), 2
        ) AS cumulative_spend_pct,

        DENSE_RANK() OVER (
            ORDER BY total_purchase_value DESC
        ) AS supplier_rank

    FROM supplier_spend
)

SELECT *
FROM supplier_contribution
ORDER BY supplier_rank;
