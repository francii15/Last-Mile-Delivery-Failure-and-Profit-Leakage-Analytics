-- Last-Mile Delivery Analytics | MySQL 8.0+
-- Source: Last mile delivery.sql (project SQL script)
-- Run in numbered order after importing the Olist source tables.

USE last_mile_delivery;

CREATE OR REPLACE VIEW vw_risk_scores AS

WITH state_metrics AS (
    SELECT
        customer_state,
        COUNT(*) AS total_orders,
        SUM(is_late) AS late_orders,

        AVG(is_late) * 100
            AS late_delivery_rate,

        AVG(estimated_delay_cost)
            AS delay_cost_per_order,

        SUM(estimated_delay_cost)
            AS total_delay_cost

    FROM vw_delivery_analytics

    GROUP BY customer_state
),

normalized_metrics AS (
    SELECT
        *,

        COALESCE(
            (late_delivery_rate -
             MIN(late_delivery_rate) OVER())
            /
            NULLIF(
                MAX(late_delivery_rate) OVER()
                - MIN(late_delivery_rate) OVER(),
                0
            ), 0
        ) AS normalized_late_rate,

        COALESCE(
            (delay_cost_per_order -
             MIN(delay_cost_per_order) OVER())
            /
            NULLIF(
                MAX(delay_cost_per_order) OVER()
                - MIN(delay_cost_per_order) OVER(),
                0
            ), 0
        ) AS normalized_cost_per_order,

        COALESCE(
            (total_delay_cost -
             MIN(total_delay_cost) OVER())
            /
            NULLIF(
                MAX(total_delay_cost) OVER()
                - MIN(total_delay_cost) OVER(),
                0
            ), 0
        ) AS normalized_total_cost

    FROM state_metrics
),

risk_scores AS (
    SELECT
        *,

        (
            normalized_late_rate * 0.35
            + normalized_cost_per_order * 0.40
            + normalized_total_cost * 0.25
        ) * 100 AS operational_risk_score,

        (
            normalized_late_rate * 0.25
            + normalized_cost_per_order * 0.25
            + normalized_total_cost * 0.50
        ) * 100 AS financial_priority_score,

        CASE
            WHEN total_orders >= 300
            THEN 'Eligible'
            ELSE 'Low sample size'
        END AS sample_status

    FROM normalized_metrics
),

ranked_states AS (
    SELECT
        customer_state,

        RANK() OVER(
            ORDER BY operational_risk_score DESC
        ) AS operational_rank,

        RANK() OVER(
            ORDER BY financial_priority_score DESC
        ) AS financial_rank

    FROM risk_scores

    WHERE sample_status = 'Eligible'
)

SELECT
    r.*,

    s.operational_rank,
    s.financial_rank,

    CAST(s.operational_rank AS SIGNED)
    - CAST(s.financial_rank AS SIGNED)
        AS rank_change,

    CASE
        WHEN r.sample_status = 'Low sample size'
        THEN 'Not ranked'

        WHEN s.financial_rank < s.operational_rank
        THEN 'Increased priority'

        WHEN s.financial_rank > s.operational_rank
        THEN 'Decreased priority'

        ELSE 'Unchanged priority'
    END AS priority_change

FROM risk_scores AS r

LEFT JOIN ranked_states AS s
    ON r.customer_state = s.customer_state;
