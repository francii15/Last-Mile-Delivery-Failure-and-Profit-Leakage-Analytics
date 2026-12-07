-- Last-Mile Delivery Analytics | MySQL 8.0+
-- Source: Last mile delivery.sql (project SQL script)
-- Run in numbered order after importing the Olist source tables.

USE last_mile_delivery;

CREATE OR REPLACE VIEW vw_delivery_analytics AS

WITH item_routes AS (
    SELECT
        oi.order_id,
        oi.order_item_id,
        oi.price,
        oi.freight_value,

        CASE
            WHEN s.seller_state IS NULL
              OR c.customer_state IS NULL
            THEN NULL

            WHEN s.seller_state <> c.customer_state
            THEN 1

            ELSE 0
        END AS is_interstate

    FROM order_items AS oi

    JOIN orders AS o
        ON oi.order_id = o.order_id

    JOIN customers AS c
        ON o.customer_id = c.customer_id

    JOIN sellers AS s
        ON oi.seller_id = s.seller_id
),

order_summary AS (
    SELECT
        order_id,
        COUNT(*) AS total_items,
        SUM(price) AS total_item_value,
        SUM(freight_value) AS total_freight,

        CASE
            WHEN COUNT(is_interstate) < COUNT(*)
            THEN NULL
            ELSE MAX(is_interstate)
        END AS interstate_flag

    FROM item_routes
    GROUP BY order_id
),

delivery_data AS (
    SELECT
        o.order_id,
        o.customer_id,
        c.customer_city,
        c.customer_state,

        o.order_purchase_timestamp,
        o.order_approved_at,
        o.order_delivered_carrier_date,
        o.order_delivered_customer_date,
        o.order_estimated_delivery_date,

        DATE(o.order_purchase_timestamp)
            AS purchase_date,

        DATE_FORMAT(
            o.order_purchase_timestamp, '%Y-%m'
        ) AS order_month,

        TIMESTAMPDIFF(
            SECOND,
            o.order_purchase_timestamp,
            o.order_delivered_customer_date
        ) / 86400.0 AS delivery_days,

        DATEDIFF(
            o.order_delivered_customer_date,
            o.order_estimated_delivery_date
        ) AS delay_days,

        CASE
            WHEN DATEDIFF(
                o.order_delivered_customer_date,
                o.order_estimated_delivery_date
            ) > 0
            THEN 1
            ELSE 0
        END AS is_late,

        r.total_items,
        r.total_item_value,
        r.total_freight,
        r.interstate_flag

    FROM orders AS o

    JOIN customers AS c
        ON o.customer_id = c.customer_id

    JOIN order_summary AS r
        ON o.order_id = r.order_id

    WHERE o.order_status = 'delivered'
      AND o.order_delivered_customer_date IS NOT NULL
      AND o.order_estimated_delivery_date IS NOT NULL
)

SELECT
    *,

    CASE
        WHEN is_late = 1 THEN 'Late'
        ELSE 'On-time'
    END AS delivery_status,

    CASE
        WHEN interstate_flag IS NULL
        THEN 'Unknown'

        WHEN interstate_flag = 1
        THEN 'Interstate involved'

        ELSE 'Same-state only'
    END AS route_type,

    total_freight * 100.0
        / NULLIF(total_item_value, 0)
        AS freight_burden_pct,

    LEAST(GREATEST(delay_days, 0), 30)
        AS chargeable_delay_days,

    LEAST(GREATEST(delay_days, 0), 30)
        * 1.50 AS estimated_delay_cost,

    5.00
        + (interstate_flag * 4.00)
        + (LEAST(GREATEST(delay_days, 0), 30) * 1.50)
        AS estimated_operating_cost,

    CASE
        WHEN order_delivered_carrier_date < order_approved_at
        THEN 1 ELSE 0
    END AS approval_handover_issue,

    CASE
        WHEN order_delivered_customer_date
             < order_delivered_carrier_date
        THEN 1 ELSE 0
    END AS carrier_delivery_issue,

    CASE
        WHEN delivery_days > 60
        THEN 1 ELSE 0
    END AS extreme_delivery_duration,

    CASE
        WHEN order_delivered_carrier_date < order_approved_at
          OR order_delivered_customer_date
             < order_delivered_carrier_date
        THEN 1 ELSE 0
    END AS timestamp_issue

FROM delivery_data;
