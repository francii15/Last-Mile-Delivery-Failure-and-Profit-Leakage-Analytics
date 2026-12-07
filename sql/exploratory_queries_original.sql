create database if not exists last_mile_delivery;
use last_mile_delivery;
show databases;
create table customers(
customer_id VARCHAR(32) PRIMARY KEY,
customer_unique_id varchar(32) Not null,
customer_zip_code_prefix char(5),
customer_city varchar(100),
customer_state char(2));

CREATE TABLE orders (
    order_id VARCHAR(32) PRIMARY KEY,
    customer_id VARCHAR(32) NOT NULL,
    order_status VARCHAR(30),
    order_purchase_timestamp DATETIME,
    order_approved_at DATETIME,
    order_delivered_carrier_date DATETIME,
    order_delivered_customer_date DATETIME,
    order_estimated_delivery_date DATETIME,

    FOREIGN KEY (customer_id)
        REFERENCES customers(customer_id)
);
SHOW TABLES;

DESCRIBE customers;
USE last_mile_delivery;

CREATE TABLE sellers (
    seller_id VARCHAR(32) PRIMARY KEY,
    seller_zip_code_prefix CHAR(5),
    seller_city VARCHAR(100),
    seller_state CHAR(2)
);

CREATE TABLE order_items (
    order_id VARCHAR(32) NOT NULL,
    order_item_id INT NOT NULL,
    product_id VARCHAR(32),
    seller_id VARCHAR(32) NOT NULL,
    shipping_limit_date DATETIME,
    price DECIMAL(10,2),
    freight_value DECIMAL(10,2),

    PRIMARY KEY (order_id, order_item_id),

    FOREIGN KEY (order_id)
        REFERENCES orders(order_id),

    FOREIGN KEY (seller_id)
        REFERENCES sellers(seller_id)
);
SHOW TABLES;
DESCRIBE order_items;
USE last_mile_delivery;

SELECT COUNT(*) FROM customers;
USE last_mile_delivery;

SELECT COUNT(*) AS total_customers
FROM customers;

update customers 
set customer_zip_code_prefix = 
lpad(customer_zip_code_prefix,5,'0')
where char_length(customer_zip_code_prefix)<5;

SELECT 'sellers' AS table_name, COUNT(*) AS total_rows
FROM sellers

UNION ALL

SELECT 'orders', COUNT(*)
FROM orders

UNION ALL

SELECT 'order_items', COUNT(*)
FROM order_items;

USE last_mile_delivery;

SELECT 'customers' AS table_name, COUNT(*) AS total_rows
FROM customers

UNION ALL

SELECT 'sellers', COUNT(*)
FROM sellers

UNION ALL

SELECT 'orders', COUNT(*)
FROM orders

UNION ALL

SELECT 'order_items', COUNT(*)
FROM order_items;


SELECT DATABASE();
USE last_mile_delivery;

SELECT 'customers' AS table_name, COUNT(*) AS total_rows
FROM customers

UNION ALL

SELECT 'sellers', COUNT(*)
FROM sellers

UNION ALL

SELECT 'orders', COUNT(*)
FROM orders

UNION ALL

SELECT 'order_items', COUNT(*)
FROM order_items;

USE last_mile_delivery;

SELECT COUNT(*) AS total_orders
FROM orders;

SELECT
    order_status,
    COUNT(*) AS total_orders
FROM orders
GROUP BY order_status
ORDER BY total_orders DESC;

SELECT COUNT(*) AS completed_orders
FROM orders
WHERE order_status = 'delivered'
AND order_delivered_customer_date IS NOT NULL;

SELECT
    order_id,
    order_purchase_timestamp,
    order_delivered_customer_date,
    TIMESTAMPDIFF(
        SECOND,
        order_purchase_timestamp,
        order_delivered_customer_date
    ) / 86400.0 AS delivery_days
FROM orders
WHERE order_status = 'delivered'
AND order_delivered_customer_date IS NOT NULL
LIMIT 10;

SELECT
    COUNT(*) AS completed_orders,
    ROUND(
        AVG(
            TIMESTAMPDIFF(
                SECOND,
                order_purchase_timestamp,
                order_delivered_customer_date
            ) / 86400.0
        ), 2
    ) AS avg_delivery_days
FROM orders
WHERE order_status = 'delivered'
AND order_delivered_customer_date IS NOT NULL;

SELECT
    order_id,
    order_estimated_delivery_date,
    order_delivered_customer_date,

    CASE
        WHEN DATE(order_delivered_customer_date)
             > DATE(order_estimated_delivery_date)
        THEN 1
        ELSE 0
    END AS is_late

FROM orders
WHERE order_status = 'delivered'
AND order_delivered_customer_date IS NOT NULL
AND order_estimated_delivery_date IS NOT NULL
LIMIT 10;

SELECT
    COUNT(*) AS completed_orders,

    SUM(
        CASE
            WHEN DATE(order_delivered_customer_date)
                 > DATE(order_estimated_delivery_date)
            THEN 1
            ELSE 0
        END
    ) AS late_orders,

    ROUND(
        AVG(
            CASE
                WHEN DATE(order_delivered_customer_date)
                     > DATE(order_estimated_delivery_date)
                THEN 1
                ELSE 0
            END
        ) * 100, 2
    ) AS late_delivery_rate,

    ROUND(
        AVG(
            TIMESTAMPDIFF(
                SECOND,
                order_purchase_timestamp,
                order_delivered_customer_date
            ) / 86400.0
        ), 2
    ) AS avg_delivery_days

FROM orders
WHERE order_status = 'delivered'
AND order_delivered_customer_date IS NOT NULL
AND order_estimated_delivery_date IS NOT NULL;

SELECT
    o.order_id,
    o.order_status,
    c.customer_city,
    c.customer_state
FROM orders AS o
JOIN customers AS c
    ON o.customer_id = c.customer_id
LIMIT 10;
use last_mile_delivery;

WITH completed_deliveries AS (
    SELECT
        o.order_id,
        c.customer_state,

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
            WHEN DATE(o.order_delivered_customer_date)
                 > DATE(o.order_estimated_delivery_date)
            THEN 1
            ELSE 0
        END AS is_late

    FROM orders AS o
    JOIN customers AS c
        ON o.customer_id = c.customer_id

    WHERE o.order_status = 'delivered'
      AND o.order_delivered_customer_date IS NOT NULL
      AND o.order_estimated_delivery_date IS NOT NULL
)

SELECT *
FROM completed_deliveries
LIMIT 10;

WITH completed_deliveries AS (
    SELECT
        o.order_id,
        c.customer_state,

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
            WHEN DATE(o.order_delivered_customer_date)
                 > DATE(o.order_estimated_delivery_date)
            THEN 1
            ELSE 0
        END AS is_late

    FROM orders AS o
    JOIN customers AS c
        ON o.customer_id = c.customer_id

    WHERE o.order_status = 'delivered'
      AND o.order_delivered_customer_date IS NOT NULL
      AND o.order_estimated_delivery_date IS NOT NULL
)

SELECT
    customer_state,
    COUNT(*) AS total_orders,
    SUM(is_late) AS late_orders,
    ROUND(AVG(delivery_days), 2) AS avg_delivery_days,
    ROUND(AVG(is_late) * 100, 2) AS late_delivery_rate,

    ROUND(
        AVG(
            CASE
                WHEN is_late = 1 THEN delay_days
            END
        ), 2
    ) AS avg_delay_days

FROM completed_deliveries
GROUP BY customer_state
ORDER BY late_delivery_rate DESC;

WITH state_performance AS (
    SELECT
        c.customer_state,
        COUNT(*) AS total_orders,

        SUM(
            CASE
                WHEN DATE(o.order_delivered_customer_date)
                   > DATE(o.order_estimated_delivery_date)
                THEN 1
                ELSE 0
            END
        ) AS late_orders

    FROM orders AS o
    JOIN customers AS c
        ON o.customer_id = c.customer_id

    WHERE o.order_status = 'delivered'
      AND o.order_delivered_customer_date IS NOT NULL
      AND o.order_estimated_delivery_date IS NOT NULL

    GROUP BY c.customer_state
)

SELECT
    customer_state,
    total_orders,
    late_orders,

    ROUND(
        late_orders * 100.0 / total_orders, 2
    ) AS late_delivery_rate,

    RANK() OVER(
        ORDER BY late_orders * 1.0 / total_orders DESC
    ) AS delay_rank

FROM state_performance
ORDER BY delay_rank;

WITH state_performance AS (
    SELECT
        c.customer_state,
        COUNT(*) AS total_orders,

        SUM(
            CASE
                WHEN DATE(o.order_delivered_customer_date)
                   > DATE(o.order_estimated_delivery_date)
                THEN 1
                ELSE 0
            END
        ) AS late_orders

    FROM orders AS o
    JOIN customers AS c
        ON o.customer_id = c.customer_id

    WHERE o.order_status = 'delivered'
      AND o.order_delivered_customer_date IS NOT NULL
      AND o.order_estimated_delivery_date IS NOT NULL

    GROUP BY c.customer_state
)

SELECT
    customer_state,
    total_orders,
    late_orders,

    SUM(late_orders) OVER() AS company_late_orders,

    ROUND(
        late_orders * 100.0
        / SUM(late_orders) OVER(), 2
    ) AS late_order_contribution,

    DENSE_RANK() OVER(
        ORDER BY late_orders DESC
    ) AS volume_rank

FROM state_performance
ORDER BY volume_rank;

WITH state_performance AS (
    SELECT
        c.customer_state,
        COUNT(*) AS total_orders,

        SUM(
            CASE
                WHEN DATE(o.order_delivered_customer_date)
                   > DATE(o.order_estimated_delivery_date)
                THEN 1
                ELSE 0
            END
        ) AS late_orders

    FROM orders AS o
    JOIN customers AS c
        ON o.customer_id = c.customer_id

    WHERE o.order_status = 'delivered'
      AND o.order_delivered_customer_date IS NOT NULL
      AND o.order_estimated_delivery_date IS NOT NULL

    GROUP BY c.customer_state
),

benchmark AS (
    SELECT
        *,
        SUM(late_orders) OVER() * 1.0
        / SUM(total_orders) OVER() AS company_late_rate

    FROM state_performance
)

SELECT
    customer_state,
    total_orders,
    late_orders,

    ROUND(
        company_late_rate * 100, 2
    ) AS benchmark_rate,

    ROUND(
        total_orders * company_late_rate, 2
    ) AS expected_late_orders,

    ROUND(
        late_orders -
        (total_orders * company_late_rate), 2
    ) AS excess_late_orders

FROM benchmark
ORDER BY excess_late_orders DESC;
SELECT
    DATE_FORMAT(
        order_purchase_timestamp, '%Y-%m'
    ) AS order_month,

    COUNT(*) AS total_orders,

    SUM(
        CASE
            WHEN DATE(order_delivered_customer_date)
                 > DATE(order_estimated_delivery_date)
            THEN 1
            ELSE 0
        END
    ) AS late_orders,

    ROUND(
        AVG(
            TIMESTAMPDIFF(
                SECOND,
                order_purchase_timestamp,
                order_delivered_customer_date
            ) / 86400.0
        ), 2
    ) AS avg_delivery_days

FROM orders

WHERE order_status = 'delivered'
  AND order_delivered_customer_date IS NOT NULL
  AND order_estimated_delivery_date IS NOT NULL

GROUP BY order_month
ORDER BY order_month;

WITH monthly_performance AS (
    SELECT
        DATE_FORMAT(
            order_purchase_timestamp, '%Y-%m'
        ) AS order_month,

        COUNT(*) AS total_orders,

        SUM(
            CASE
                WHEN DATE(order_delivered_customer_date)
                     > DATE(order_estimated_delivery_date)
                THEN 1
                ELSE 0
            END
        ) AS late_orders

    FROM orders

    WHERE order_status = 'delivered'
      AND order_delivered_customer_date IS NOT NULL
      AND order_estimated_delivery_date IS NOT NULL

    GROUP BY order_month
)

SELECT
    order_month,
    total_orders,
    late_orders,

    LAG(late_orders) OVER(
        ORDER BY order_month
    ) AS previous_month_late_orders,

    late_orders - LAG(late_orders) OVER(
        ORDER BY order_month
    ) AS late_order_change

FROM monthly_performance
ORDER BY order_month;

WITH monthly_performance AS (
    SELECT
        DATE_FORMAT(
            order_purchase_timestamp, '%Y-%m'
        ) AS order_month,

        COUNT(*) AS total_orders,

        SUM(
            CASE
                WHEN DATE(order_delivered_customer_date)
                     > DATE(order_estimated_delivery_date)
                THEN 1
                ELSE 0
            END
        ) AS late_orders

    FROM orders

    WHERE order_status = 'delivered'
      AND order_delivered_customer_date IS NOT NULL
      AND order_estimated_delivery_date IS NOT NULL

    GROUP BY order_month
),

monthly_comparison AS (
    SELECT
        *,

        LAG(late_orders) OVER(
            ORDER BY order_month
        ) AS previous_late_orders

    FROM monthly_performance
)

SELECT
    order_month,
    total_orders,
    late_orders,
    previous_late_orders,

    ROUND(
        (late_orders - previous_late_orders) * 100.0
        / NULLIF(previous_late_orders, 0),
        2
    ) AS mom_late_order_change_pct

FROM monthly_comparison
ORDER BY order_month;

WITH monthly_performance AS (
    SELECT
        DATE_FORMAT(
            order_purchase_timestamp, '%Y-%m'
        ) AS order_month,

        COUNT(*) AS total_orders,

        SUM(
            CASE
                WHEN DATE(order_delivered_customer_date)
                     > DATE(order_estimated_delivery_date)
                THEN 1
                ELSE 0
            END
        ) AS late_orders

    FROM orders

    WHERE order_status = 'delivered'
      AND order_delivered_customer_date IS NOT NULL
      AND order_estimated_delivery_date IS NOT NULL

    GROUP BY order_month
)

SELECT
    order_month,
    total_orders,
    late_orders,

    ROUND(
        late_orders * 100.0 / total_orders, 2
    ) AS late_delivery_rate,

    ROUND(
        AVG(late_orders * 100.0 / total_orders)
        OVER(
            ORDER BY order_month
            ROWS BETWEEN 2 PRECEDING
            AND CURRENT ROW
        ), 2
    ) AS rolling_3_month_late_rate

FROM monthly_performance
ORDER BY order_month;

WITH monthly_state_performance AS (
    SELECT
        c.customer_state,

        DATE_FORMAT(
            o.order_purchase_timestamp, '%Y-%m'
        ) AS order_month,

        COUNT(*) AS total_orders,

        AVG(
            CASE
                WHEN DATE(o.order_delivered_customer_date)
                     > DATE(o.order_estimated_delivery_date)
                THEN 1
                ELSE 0
            END
        ) * 100 AS late_delivery_rate

    FROM orders AS o

    JOIN customers AS c
        ON o.customer_id = c.customer_id

    WHERE o.order_status = 'delivered'
      AND o.order_delivered_customer_date IS NOT NULL
      AND o.order_estimated_delivery_date IS NOT NULL

    GROUP BY c.customer_state, order_month
)

SELECT
    customer_state,
    order_month,
    total_orders,
    ROUND(late_delivery_rate, 2) AS late_delivery_rate,

    ROUND(
        LAG(late_delivery_rate) OVER(
            PARTITION BY customer_state
            ORDER BY order_month
        ), 2
    ) AS previous_late_rate,

    ROUND(
        late_delivery_rate -
        LAG(late_delivery_rate) OVER(
            PARTITION BY customer_state
            ORDER BY order_month
        ), 2
    ) AS late_rate_change_pp

FROM monthly_state_performance
ORDER BY customer_state, order_month;

SELECT *
FROM order_items
LIMIT 10;
SELECT
    order_id,
    COUNT(*) AS total_items,
    SUM(price) AS total_item_value,
    SUM(freight_value) AS total_freight
FROM order_items
GROUP BY order_id
LIMIT 10;

WITH order_freight AS (
    SELECT
        order_id,
        SUM(price) AS total_item_value,
        SUM(freight_value) AS total_freight
    FROM order_items
    GROUP BY order_id
),

delivery_financial AS (
    SELECT
        o.order_id,
        f.total_item_value,
        f.total_freight,

        CASE
            WHEN DATE(o.order_delivered_customer_date)
                 > DATE(o.order_estimated_delivery_date)
            THEN 'Late'
            ELSE 'On-time'
        END AS delivery_status

    FROM orders AS o

    JOIN order_freight AS f
        ON o.order_id = f.order_id

    WHERE o.order_status = 'delivered'
      AND o.order_delivered_customer_date IS NOT NULL
      AND o.order_estimated_delivery_date IS NOT NULL
)

SELECT
    delivery_status,
    COUNT(*) AS total_orders,
    ROUND(AVG(total_freight), 2) AS avg_freight,
    ROUND(SUM(total_freight), 2) AS total_freight

FROM delivery_financial
GROUP BY delivery_status;

WITH order_freight AS (
    SELECT
        order_id,
        SUM(freight_value) AS total_freight
    FROM order_items
    GROUP BY order_id
)

SELECT
    c.customer_state,
    COUNT(*) AS total_orders,

    ROUND(
        AVG(f.total_freight), 2
    ) AS avg_freight,

    ROUND(
        SUM(f.total_freight), 2
    ) AS total_freight,

    SUM(
        CASE
            WHEN DATE(o.order_delivered_customer_date)
                 > DATE(o.order_estimated_delivery_date)
            THEN 1
            ELSE 0
        END
    ) AS late_orders,

    ROUND(
        AVG(
            CASE
                WHEN DATE(o.order_delivered_customer_date)
                     > DATE(o.order_estimated_delivery_date)
                THEN 1
                ELSE 0
            END
        ) * 100, 2
    ) AS late_delivery_rate

FROM orders AS o

JOIN customers AS c
    ON o.customer_id = c.customer_id

JOIN order_freight AS f
    ON o.order_id = f.order_id

WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
  AND o.order_estimated_delivery_date IS NOT NULL

GROUP BY c.customer_state
ORDER BY avg_freight DESC;

WITH order_freight AS (
    SELECT
        order_id,
        SUM(price) AS total_item_value,
        SUM(freight_value) AS total_freight
    FROM order_items
    GROUP BY order_id
)

SELECT
    order_id,
    total_item_value,
    total_freight,

    ROUND(
        total_freight * 100.0
        / NULLIF(total_item_value, 0),
        2
    ) AS freight_burden_pct

FROM order_freight
LIMIT 10;

WITH order_freight AS (
    SELECT
        order_id,
        SUM(price) AS total_item_value,
        SUM(freight_value) AS total_freight
    FROM order_items
    GROUP BY order_id
),

financial_analysis AS (
    SELECT
        o.order_id,

        CASE
            WHEN DATE(o.order_delivered_customer_date)
                 > DATE(o.order_estimated_delivery_date)
            THEN 'Late'
            ELSE 'On-time'
        END AS delivery_status,

        f.total_freight * 100.0
        / NULLIF(f.total_item_value, 0)
        AS freight_burden_pct

    FROM orders AS o

    JOIN order_freight AS f
        ON o.order_id = f.order_id

    WHERE o.order_status = 'delivered'
      AND o.order_delivered_customer_date IS NOT NULL
      AND o.order_estimated_delivery_date IS NOT NULL
)

SELECT
    delivery_status,
    COUNT(*) AS total_orders,

    ROUND(
        AVG(freight_burden_pct), 2
    ) AS avg_freight_burden

FROM financial_analysis
GROUP BY delivery_status;

SELECT
    o.order_id,
    oi.order_item_id,
    s.seller_state,
    c.customer_state,
    oi.price,
    oi.freight_value

FROM orders AS o

JOIN customers AS c
    ON o.customer_id = c.customer_id

JOIN order_items AS oi
    ON o.order_id = oi.order_id

JOIN sellers AS s
    ON oi.seller_id = s.seller_id

LIMIT 10;

SELECT
    o.order_id,
    oi.order_item_id,
    s.seller_state,
    c.customer_state,

    CASE
        WHEN s.seller_state IS NULL
          OR c.customer_state IS NULL
        THEN 'Unknown'

        WHEN s.seller_state = c.customer_state
        THEN 'Same-state'

        ELSE 'Interstate'
    END AS route_type

FROM orders AS o

JOIN customers AS c
    ON o.customer_id = c.customer_id

JOIN order_items AS oi
    ON o.order_id = oi.order_id

JOIN sellers AS s
    ON oi.seller_id = s.seller_id

LIMIT 10;
WITH item_routes AS (
    SELECT
        o.order_id,
        oi.freight_value,
        oi.price,

        CASE
            WHEN s.seller_state IS NULL
              OR c.customer_state IS NULL
            THEN NULL

            WHEN s.seller_state <> c.customer_state
            THEN 1

            ELSE 0
        END AS is_interstate

    FROM orders AS o

    JOIN customers AS c
        ON o.customer_id = c.customer_id

    JOIN order_items AS oi
        ON o.order_id = oi.order_id

    JOIN sellers AS s
        ON oi.seller_id = s.seller_id
)

SELECT
    order_id,
    COUNT(*) AS total_items,
    SUM(freight_value) AS total_freight,
    SUM(price) AS total_item_value,

    CASE
        WHEN COUNT(is_interstate) < COUNT(*)
        THEN 'Unknown'

        WHEN MAX(is_interstate) = 1
        THEN 'Interstate involved'

        ELSE 'Same-state only'
    END AS route_type

FROM item_routes
GROUP BY order_id
LIMIT 10;

WITH item_routes AS (
    SELECT
        o.order_id,
        oi.freight_value,

        CASE
            WHEN s.seller_state IS NULL
              OR c.customer_state IS NULL
            THEN NULL

            WHEN s.seller_state <> c.customer_state
            THEN 1

            ELSE 0
        END AS is_interstate

    FROM orders AS o

    JOIN customers AS c
        ON o.customer_id = c.customer_id

    JOIN order_items AS oi
        ON o.order_id = oi.order_id

    JOIN sellers AS s
        ON oi.seller_id = s.seller_id
),

order_routes AS (
    SELECT
        order_id,
        SUM(freight_value) AS total_freight,

        CASE
            WHEN COUNT(is_interstate) < COUNT(*)
            THEN 'Unknown'

            WHEN MAX(is_interstate) = 1
            THEN 'Interstate involved'

            ELSE 'Same-state only'
        END AS route_type

    FROM item_routes
    GROUP BY order_id
),

route_analysis AS (
    SELECT
        o.order_id,
        r.route_type,
        r.total_freight,

        TIMESTAMPDIFF(
            SECOND,
            o.order_purchase_timestamp,
            o.order_delivered_customer_date
        ) / 86400.0 AS delivery_days,

        CASE
            WHEN DATE(o.order_delivered_customer_date)
                 > DATE(o.order_estimated_delivery_date)
            THEN 1
            ELSE 0
        END AS is_late

    FROM orders AS o

    JOIN order_routes AS r
        ON o.order_id = r.order_id

    WHERE o.order_status = 'delivered'
      AND o.order_delivered_customer_date IS NOT NULL
      AND o.order_estimated_delivery_date IS NOT NULL
)

SELECT
    route_type,
    COUNT(*) AS total_orders,
    SUM(is_late) AS late_orders,
    ROUND(AVG(total_freight), 2) AS avg_freight,
    ROUND(AVG(delivery_days), 2) AS avg_delivery_days,
    ROUND(AVG(is_late) * 100, 2) AS late_delivery_rate

FROM route_analysis
GROUP BY route_type;

WITH route_orders AS (
    SELECT DISTINCT
        o.order_id,
        s.seller_state,
        c.customer_state,

        CASE
            WHEN DATE(o.order_delivered_customer_date)
                 > DATE(o.order_estimated_delivery_date)
            THEN 1
            ELSE 0
        END AS is_late

    FROM orders AS o

    JOIN customers AS c
        ON o.customer_id = c.customer_id

    JOIN order_items AS oi
        ON o.order_id = oi.order_id

    JOIN sellers AS s
        ON oi.seller_id = s.seller_id

    WHERE o.order_status = 'delivered'
      AND o.order_delivered_customer_date IS NOT NULL
      AND o.order_estimated_delivery_date IS NOT NULL
      AND s.seller_state <> c.customer_state
)

SELECT
    seller_state,
    customer_state,

    CONCAT(
        seller_state, ' -> ', customer_state
    ) AS delivery_route,

    COUNT(*) AS total_orders,
    SUM(is_late) AS late_orders,

    ROUND(
        AVG(is_late) * 100, 2
    ) AS late_delivery_rate

FROM route_orders

GROUP BY seller_state, customer_state

HAVING COUNT(*) >= 100

ORDER BY late_delivery_rate DESC

LIMIT 15;

SET @base_cost = 5.00;

SET @interstate_cost = 4.00;

SET @daily_delay_cost = 1.50;

SET @max_delay_days = 30;

SELECT
    @base_cost,
    @interstate_cost,
    @daily_delay_cost,
    @max_delay_days;
    
   SELECT
    order_id,

    DATEDIFF(
        order_delivered_customer_date,
        order_estimated_delivery_date
    ) AS delay_days,

    LEAST(
        GREATEST(
            DATEDIFF(
                order_delivered_customer_date,
                order_estimated_delivery_date
            ), 0
        ),
        @max_delay_days
    ) AS chargeable_delay_days

FROM orders

WHERE order_status = 'delivered'
  AND order_delivered_customer_date IS NOT NULL
  AND order_estimated_delivery_date IS NOT NULL

LIMIT 20;

WITH item_routes AS (
    SELECT
        o.order_id,
        oi.freight_value,
        oi.price,

        CASE
            WHEN s.seller_state IS NULL
              OR c.customer_state IS NULL
            THEN NULL

            WHEN s.seller_state <> c.customer_state
            THEN 1

            ELSE 0
        END AS is_interstate

    FROM orders AS o

    JOIN customers AS c
        ON o.customer_id = c.customer_id

    JOIN order_items AS oi
        ON o.order_id = oi.order_id

    JOIN sellers AS s
        ON oi.seller_id = s.seller_id
),

order_routes AS (
    SELECT
        order_id,
        SUM(freight_value) AS total_freight,
        SUM(price) AS total_item_value,

        CASE
            WHEN COUNT(is_interstate) < COUNT(*)
            THEN NULL

            ELSE MAX(is_interstate)
        END AS interstate_flag

    FROM item_routes
    GROUP BY order_id
),

cost_data AS (
    SELECT
        o.order_id,
        c.customer_state,
        r.total_freight,
        r.total_item_value,
        r.interstate_flag,

        DATEDIFF(
            o.order_delivered_customer_date,
            o.order_estimated_delivery_date
        ) AS delay_days,

        LEAST(
            GREATEST(
                DATEDIFF(
                    o.order_delivered_customer_date,
                    o.order_estimated_delivery_date
                ), 0
            ),
            @max_delay_days
        ) AS chargeable_delay_days

    FROM orders AS o

    JOIN customers AS c
        ON o.customer_id = c.customer_id

    JOIN order_routes AS r
        ON o.order_id = r.order_id

    WHERE o.order_status = 'delivered'
      AND o.order_delivered_customer_date IS NOT NULL
      AND o.order_estimated_delivery_date IS NOT NULL
)

SELECT
    order_id,
    customer_state,
    total_freight,
    total_item_value,
    interstate_flag,
    delay_days,
    chargeable_delay_days,

    ROUND(
        chargeable_delay_days * @daily_delay_cost,
        2
    ) AS estimated_delay_cost,

    ROUND(
        @base_cost
        + (interstate_flag * @interstate_cost)
        + (chargeable_delay_days * @daily_delay_cost),
        2
    ) AS estimated_operating_cost

FROM cost_data

LIMIT 20;

WITH order_routes AS (
    SELECT
        o.order_id,
        SUM(oi.freight_value) AS total_freight,

        CASE
            WHEN COUNT(s.seller_state) < COUNT(*)
              OR COUNT(c.customer_state) < COUNT(*)
            THEN NULL

            ELSE MAX(
                CASE
                    WHEN s.seller_state <> c.customer_state
                    THEN 1
                    ELSE 0
                END
            )
        END AS interstate_flag

    FROM orders AS o

    JOIN customers AS c
        ON o.customer_id = c.customer_id

    JOIN order_items AS oi
        ON o.order_id = oi.order_id

    JOIN sellers AS s
        ON oi.seller_id = s.seller_id

    GROUP BY o.order_id
),

cost_data AS (
    SELECT
        o.order_id,
        c.customer_state,
        r.total_freight,
        r.interstate_flag,

        LEAST(
            GREATEST(
                DATEDIFF(
                    o.order_delivered_customer_date,
                    o.order_estimated_delivery_date
                ), 0
            ),
            @max_delay_days
        ) AS chargeable_delay_days

    FROM orders AS o

    JOIN customers AS c
        ON o.customer_id = c.customer_id

    JOIN order_routes AS r
        ON o.order_id = r.order_id

    WHERE o.order_status = 'delivered'
      AND o.order_delivered_customer_date IS NOT NULL
      AND o.order_estimated_delivery_date IS NOT NULL
)

SELECT
    customer_state,
    COUNT(*) AS total_orders,

    ROUND(AVG(total_freight), 2)
        AS avg_freight,

    ROUND(
        SUM(
            @base_cost
            + (interstate_flag * @interstate_cost)
            + (chargeable_delay_days * @daily_delay_cost)
        ), 2
    ) AS total_estimated_operating_cost,

    ROUND(
        SUM(
            chargeable_delay_days * @daily_delay_cost
        ), 2
    ) AS total_estimated_delay_cost,

    ROUND(
        AVG(
            chargeable_delay_days * @daily_delay_cost
        ), 2
    ) AS delay_cost_per_order

FROM cost_data

GROUP BY customer_state

ORDER BY total_estimated_delay_cost DESC;

SET
    @late_rate_weight = 0.35,
    @cost_per_order_weight = 0.40,
    @total_cost_weight = 0.25,
    @daily_delay_cost = 1.50,
    @max_delay_days = 30,
    @min_orders = 300;
    
    SELECT
    @late_rate_weight,
    @cost_per_order_weight,
    @total_cost_weight,
    @daily_delay_cost,
    @max_delay_days,
    @min_orders;
    
    SELECT
    @late_rate_weight
    + @cost_per_order_weight
    + @total_cost_weight AS total_weight;
    
    WITH delivery_data AS (
    SELECT
        o.order_id,
        c.customer_state,

        CASE
            WHEN DATEDIFF(
                o.order_delivered_customer_date,
                o.order_estimated_delivery_date
            ) > 0
            THEN 1
            ELSE 0
        END AS is_late,

        LEAST(
            GREATEST(
                DATEDIFF(
                    o.order_delivered_customer_date,
                    o.order_estimated_delivery_date
                ), 0
            ),
            @max_delay_days
        ) * @daily_delay_cost AS estimated_delay_cost

    FROM orders AS o

    JOIN customers AS c
        ON o.customer_id = c.customer_id

    WHERE o.order_status = 'delivered'
      AND o.order_delivered_customer_date IS NOT NULL
      AND o.order_estimated_delivery_date IS NOT NULL
)

SELECT
    customer_state,
    COUNT(*) AS total_orders,
    SUM(is_late) AS late_orders,

    AVG(is_late) * 100
        AS late_delivery_rate,

    AVG(estimated_delay_cost)
        AS delay_cost_per_order,

    SUM(estimated_delay_cost)
        AS total_estimated_delay_cost

FROM delivery_data

GROUP BY customer_state;

WITH delivery_data AS (
    SELECT
        o.order_id,
        c.customer_state,

        CASE
            WHEN DATEDIFF(
                o.order_delivered_customer_date,
                o.order_estimated_delivery_date
            ) > 0
            THEN 1
            ELSE 0
        END AS is_late,

        LEAST(
            GREATEST(
                DATEDIFF(
                    o.order_delivered_customer_date,
                    o.order_estimated_delivery_date
                ), 0
            ),
            @max_delay_days
        ) * @daily_delay_cost AS estimated_delay_cost

    FROM orders AS o

    JOIN customers AS c
        ON o.customer_id = c.customer_id

    WHERE o.order_status = 'delivered'
      AND o.order_delivered_customer_date IS NOT NULL
      AND o.order_estimated_delivery_date IS NOT NULL
),

state_metrics AS (
    SELECT
        customer_state,
        COUNT(*) AS total_orders,
        SUM(is_late) AS late_orders,
        AVG(is_late) * 100 AS late_delivery_rate,
        AVG(estimated_delay_cost) AS delay_cost_per_order,
        SUM(estimated_delay_cost) AS total_delay_cost

    FROM delivery_data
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
            normalized_late_rate * @late_rate_weight

            + normalized_cost_per_order
                * @cost_per_order_weight

            + normalized_total_cost
                * @total_cost_weight

        ) * 100 AS profit_leakage_risk_score,

        CASE
            WHEN total_orders >= @min_orders
            THEN 'Eligible'
            ELSE 'Low sample size'
        END AS sample_status

    FROM normalized_metrics
)

SELECT
    customer_state,
    total_orders,
    late_orders,

    ROUND(late_delivery_rate, 2)
        AS late_delivery_rate,

    ROUND(delay_cost_per_order, 2)
        AS delay_cost_per_order,

    ROUND(total_delay_cost, 2)
        AS total_delay_cost,

    ROUND(profit_leakage_risk_score, 2)
        AS profit_leakage_risk_score,

    sample_status

FROM risk_scores

ORDER BY profit_leakage_risk_score DESC;

SET
    @late_rate_weight = 0.35,
    @cost_per_order_weight = 0.40,
    @total_cost_weight = 0.25,

    @financial_late_weight = 0.25,
    @financial_per_order_weight = 0.25,
    @financial_total_cost_weight = 0.50,

    @daily_delay_cost = 1.50,
    @max_delay_days = 30,
    @min_orders = 300;
    
    SELECT
    @late_rate_weight
    + @cost_per_order_weight
    + @total_cost_weight
    AS operational_total_weight,

    @financial_late_weight
    + @financial_per_order_weight
    + @financial_total_cost_weight
    AS financial_total_weight;
    
    WITH delivery_data AS (
    SELECT
        o.order_id,
        c.customer_state,

        CASE
            WHEN DATEDIFF(
                o.order_delivered_customer_date,
                o.order_estimated_delivery_date
            ) > 0
            THEN 1
            ELSE 0
        END AS is_late,

        LEAST(
            GREATEST(
                DATEDIFF(
                    o.order_delivered_customer_date,
                    o.order_estimated_delivery_date
                ), 0
            ),
            @max_delay_days
        ) * @daily_delay_cost AS estimated_delay_cost

    FROM orders AS o

    JOIN customers AS c
        ON o.customer_id = c.customer_id

    WHERE o.order_status = 'delivered'
      AND o.order_delivered_customer_date IS NOT NULL
      AND o.order_estimated_delivery_date IS NOT NULL
),

state_metrics AS (
    SELECT
        customer_state,
        COUNT(*) AS total_orders,
        SUM(is_late) AS late_orders,

        AVG(is_late) * 100 AS late_delivery_rate,

        AVG(estimated_delay_cost)
            AS delay_cost_per_order,

        SUM(estimated_delay_cost)
            AS total_delay_cost

    FROM delivery_data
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
            normalized_late_rate
                * @late_rate_weight

            + normalized_cost_per_order
                * @cost_per_order_weight

            + normalized_total_cost
                * @total_cost_weight

        ) * 100 AS operational_risk_score,

        (
            normalized_late_rate
                * @financial_late_weight

            + normalized_cost_per_order
                * @financial_per_order_weight

            + normalized_total_cost
                * @financial_total_cost_weight

        ) * 100 AS financial_priority_score

    FROM normalized_metrics
),

eligible_states AS (
    SELECT *
    FROM risk_scores
    WHERE total_orders >= @min_orders
),

ranked_states AS (
    SELECT
        *,

        RANK() OVER(
            ORDER BY operational_risk_score DESC
        ) AS operational_rank,

        RANK() OVER(
            ORDER BY financial_priority_score DESC
        ) AS financial_rank

    FROM eligible_states
)

SELECT
    customer_state,
    total_orders,

    ROUND(late_delivery_rate, 2)
        AS late_delivery_rate,

    ROUND(total_delay_cost, 2)
        AS total_delay_cost,

    ROUND(operational_risk_score, 2)
        AS operational_risk_score,

    operational_rank,

    ROUND(financial_priority_score, 2)
        AS financial_priority_score,

    financial_rank,

    CAST(operational_rank AS SIGNED)
    - CAST(financial_rank AS SIGNED)
        AS rank_change,

    CASE
        WHEN financial_rank < operational_rank
        THEN 'Increased priority'

        WHEN financial_rank > operational_rank
        THEN 'Decreased priority'

        ELSE 'Unchanged priority'
    END AS priority_change

FROM ranked_states

ORDER BY operational_rank;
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

SHOW FULL TABLES
WHERE Table_type = 'VIEW';
SELECT *
FROM vw_delivery_analytics
LIMIT 10;

SELECT
    COUNT(*) AS total_rows,

    COUNT(DISTINCT order_id)
        AS unique_orders,

    COUNT(*) - COUNT(DISTINCT order_id)
        AS duplicate_orders

FROM vw_delivery_analytics;

SELECT
    COUNT(*) AS completed_orders,

    SUM(is_late) AS late_orders,

    COUNT(*) - SUM(is_late)
        AS on_time_orders,

    ROUND(AVG(is_late) * 100, 2)
        AS late_delivery_rate,

    ROUND(AVG(delivery_days), 2)
        AS avg_delivery_days,

    ROUND(SUM(total_freight), 2)
        AS total_freight,

    SUM(timestamp_issue)
        AS timestamp_issues,

    SUM(extreme_delivery_duration)
        AS extreme_deliveries

FROM vw_delivery_analytics;


SELECT *
FROM vw_executive_summary;

USE last_mile_delivery;

SHOW FULL TABLES
WHERE Table_type = 'VIEW';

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

SELECT *
FROM vw_executive_summary;

SHOW FULL TABLES
WHERE Table_type = 'VIEW';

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

SELECT *
FROM vw_state_performance
ORDER BY late_delivery_rate DESC;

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

SELECT *
FROM vw_monthly_performance
ORDER BY order_month;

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

SELECT *
FROM vw_route_performance;

SELECT *
FROM vw_route_performance;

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
    
    SELECT
    customer_state,
    total_orders,
    ROUND(operational_risk_score, 2)
        AS operational_risk_score,
    operational_rank,
    ROUND(financial_priority_score, 2)
        AS financial_priority_score,
    financial_rank,
    rank_change,
    sample_status
FROM vw_risk_scores
ORDER BY operational_risk_score DESC;

SHOW FULL TABLES
WHERE Table_type = 'VIEW';

SELECT
    'Master Analytics' AS source,
    COUNT(*) AS total_orders,
    SUM(is_late) AS late_orders
FROM vw_delivery_analytics

UNION ALL

SELECT
    'Executive Summary',
    completed_orders,
    late_orders
FROM vw_executive_summary

UNION ALL

SELECT
    'State Performance',
    SUM(total_orders),
    SUM(late_orders)
FROM vw_state_performance

UNION ALL

SELECT
    'Monthly Performance',
    SUM(total_orders),
    SUM(late_orders)
FROM vw_monthly_performance

UNION ALL

SELECT
    'Route Performance',
    SUM(total_orders),
    SUM(late_orders)
FROM vw_route_performance

UNION ALL

SELECT
    'Risk Scores',
    SUM(total_orders),
    SUM(late_orders)
FROM vw_risk_scores;

SELECT
    COUNT(*) AS total_states,

    SUM(
        CASE
            WHEN sample_status = 'Eligible'
            THEN 1 ELSE 0
        END
    ) AS eligible_states,

    SUM(
        CASE
            WHEN sample_status = 'Low sample size'
            THEN 1 ELSE 0
        END
    ) AS low_sample_states,

    ROUND(MIN(operational_risk_score), 2)
        AS min_risk_score,

    ROUND(MAX(operational_risk_score), 2)
        AS max_risk_score

FROM vw_risk_scores;

USE last_mile_delivery;

SELECT DATABASE() AS active_database;

SHOW FULL TABLES
WHERE Table_type = 'VIEW';

SELECT
    TABLE_NAME,
    TABLE_TYPE
FROM information_schema.TABLES
WHERE TABLE_SCHEMA = 'last_mile_delivery'
  AND TABLE_TYPE = 'VIEW'
ORDER BY TABLE_NAME;

SELECT
    completed_orders,
    late_orders,
    late_delivery_rate,
    avg_delivery_days,
    total_freight,
    total_estimated_delay_cost
FROM last_mile_delivery.vw_executive_summary;

SELECT
    SUM(total_orders) AS total_orders,
    SUM(late_orders) AS late_orders
FROM last_mile_delivery.vw_state_performance;

SELECT
    SUM(total_orders) AS total_orders,
    SUM(late_orders) AS late_orders
FROM last_mile_delivery.vw_monthly_performance;

SELECT
    SUM(total_orders) AS total_orders,
    SUM(late_orders) AS late_orders
FROM last_mile_delivery.vw_risk_scores;

SELECT
    SUM(total_orders) AS total_orders,
    SUM(late_orders) AS late_orders
FROM last_mile_delivery.vw_route_performance;