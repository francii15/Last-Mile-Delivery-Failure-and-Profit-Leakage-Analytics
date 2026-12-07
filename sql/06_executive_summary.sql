-- Last-Mile Delivery Analytics | MySQL 8.0+
-- Source: Last mile delivery.sql (project SQL script)
-- Run in numbered order after importing the Olist source tables.

USE last_mile_delivery;

CREATE OR REPLACE VIEW vw_executive_summary AS

SELECT
    COUNT(*) AS completed_orders,

    SUM(is_late) AS late_orders,

    COUNT(*) - SUM(is_late)
        AS on_time_orders,

    ROUND(AVG(is_late) * 100, 2)
        AS late_delivery_rate,

    ROUND((1 - AVG(is_late)) * 100, 2)
        AS on_time_delivery_rate,

    ROUND(AVG(delivery_days), 2)
        AS avg_delivery_days,

    ROUND(
        AVG(
            CASE
                WHEN is_late = 1
                THEN delay_days
            END
        ), 2
    ) AS avg_delay_days,

    ROUND(SUM(total_item_value), 2)
        AS total_product_value,

    ROUND(SUM(total_freight), 2)
        AS total_freight,

    ROUND(AVG(total_freight), 2)
        AS avg_freight,

    ROUND(SUM(estimated_operating_cost), 2)
        AS total_estimated_operating_cost,

    ROUND(SUM(estimated_delay_cost), 2)
        AS total_estimated_delay_cost

FROM vw_delivery_analytics;

-- Execute once all five reporting views and the executive summary view exist.
SELECT * FROM vw_executive_summary;

SELECT 'Master Analytics' AS source, COUNT(*) AS total_orders, SUM(is_late) AS late_orders
FROM vw_delivery_analytics
UNION ALL SELECT 'Executive Summary', completed_orders, late_orders FROM vw_executive_summary
UNION ALL SELECT 'State Performance', SUM(total_orders), SUM(late_orders) FROM vw_state_performance
UNION ALL SELECT 'Monthly Performance', SUM(total_orders), SUM(late_orders) FROM vw_monthly_performance
UNION ALL SELECT 'Route Performance', SUM(total_orders), SUM(late_orders) FROM vw_route_performance
UNION ALL SELECT 'Risk Scores', SUM(total_orders), SUM(late_orders) FROM vw_risk_scores;

SELECT COUNT(*) AS total_states,
       SUM(sample_status = 'Eligible') AS eligible_states,
       ROUND(MIN(operational_risk_score),2) AS min_operational_score,
       ROUND(MAX(operational_risk_score),2) AS max_operational_score
FROM vw_risk_scores;

SELECT COUNT(*) AS master_rows, COUNT(DISTINCT order_id) AS distinct_orders,
       COUNT(*) - COUNT(DISTINCT order_id) AS duplicate_orders
FROM vw_delivery_analytics;
