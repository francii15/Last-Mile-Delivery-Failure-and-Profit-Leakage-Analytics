-- Last-Mile Delivery Analytics | MySQL 8.0+
-- Source: Last mile delivery.sql (project SQL script)
-- Run in numbered order after importing the Olist source tables.

USE last_mile_delivery;

CREATE OR REPLACE VIEW vw_state_performance AS

SELECT
    customer_state,

    COUNT(*) AS total_orders,

    SUM(is_late) AS late_orders,

    COUNT(*) - SUM(is_late)
        AS on_time_orders,

    ROUND(AVG(is_late) * 100, 2)
        AS late_delivery_rate,

    ROUND(AVG(delivery_days), 2)
        AS avg_delivery_days,

    ROUND(
        AVG(
            CASE
                WHEN is_late = 1 THEN delay_days
            END
        ), 2
    ) AS avg_delay_days,

    ROUND(AVG(total_freight), 2)
        AS avg_freight,

    ROUND(SUM(total_freight), 2)
        AS total_freight,

    ROUND(SUM(estimated_operating_cost), 2)
        AS total_estimated_operating_cost,

    ROUND(SUM(estimated_delay_cost), 2)
        AS total_estimated_delay_cost,

    ROUND(AVG(estimated_delay_cost), 2)
        AS delay_cost_per_order

FROM vw_delivery_analytics

GROUP BY customer_state;

CREATE OR REPLACE VIEW vw_monthly_performance AS

SELECT
    order_month,

    COUNT(*) AS total_orders,

    SUM(is_late) AS late_orders,

    COUNT(*) - SUM(is_late)
        AS on_time_orders,

    ROUND(AVG(is_late) * 100, 2)
        AS late_delivery_rate,

    ROUND(AVG(delivery_days), 2)
        AS avg_delivery_days,

    ROUND(SUM(total_freight), 2)
        AS total_freight,

    ROUND(AVG(total_freight), 2)
        AS avg_freight,

    ROUND(SUM(estimated_delay_cost), 2)
        AS total_estimated_delay_cost

FROM vw_delivery_analytics

GROUP BY order_month;

CREATE OR REPLACE VIEW vw_route_performance AS

SELECT
    route_type,

    COUNT(*) AS total_orders,

    SUM(is_late) AS late_orders,

    COUNT(*) - SUM(is_late)
        AS on_time_orders,

    ROUND(AVG(is_late) * 100, 2)
        AS late_delivery_rate,

    ROUND(AVG(delivery_days), 2)
        AS avg_delivery_days,

    ROUND(AVG(total_freight), 2)
        AS avg_freight,

    ROUND(SUM(total_freight), 2)
        AS total_freight,

    ROUND(AVG(freight_burden_pct), 2)
        AS avg_freight_burden,

    ROUND(SUM(estimated_operating_cost), 2)
        AS total_estimated_operating_cost,

    ROUND(SUM(estimated_delay_cost), 2)
        AS total_estimated_delay_cost

FROM vw_delivery_analytics

GROUP BY route_type;
