USE ecommerce_analytics;
-- =====================================================
-- 1. BASIC DATA EXPLORATION
-- =====================================================

-- Check sample order-level data
SELECT *
FROM cleaned_orders_master
LIMIT 10;

-- Check order statuses
SELECT DISTINCT order_status
FROM cleaned_orders_master;

-- Count orders by status
SELECT
    order_status,
    COUNT(*) AS total_orders
FROM cleaned_orders_master
GROUP BY order_status
ORDER BY total_orders DESC;

-- Check only delivered orders
SELECT
    order_id,
    order_status,
    order_purchase_timestamp,
    order_value
FROM cleaned_orders_master
WHERE order_status = 'delivered'
LIMIT 10;

-- Check delivered orders that were late
SELECT
    order_id,
    order_status,
    delivery_status,
    delivery_time_days,
    order_value
FROM cleaned_orders_master
WHERE order_status = 'delivered'
  AND delivery_status = 'Late'
LIMIT 10;

-- Check canceled OR unavailable orders
SELECT
    order_id,
    order_status,
    order_purchase_timestamp,
    order_value
FROM cleaned_orders_master
WHERE order_status = 'canceled'
   OR order_status = 'unavailable'
LIMIT 10;

-- 7. Using IN instead of multiple OR conditions
SELECT
    order_id,
    order_status,
    order_purchase_timestamp,
    order_value
FROM cleaned_orders_master
WHERE order_status IN ('canceled', 'unavailable')
LIMIT 10;

-- 8. Check orders where order value is missing
SELECT
    order_id,
    order_status,
    order_value
FROM cleaned_orders_master
WHERE order_value IS NULL
LIMIT 10;

-- Step 8.2: Count missing and available order values

SELECT
    COUNT(*) AS total_orders,
    COUNT(order_value) AS available_order_values,
    COUNT(*) - COUNT(order_value) AS missing_order_values
FROM cleaned_orders_master;

-- Step 9.1: Order Value Analysis

SELECT
    ROUND(SUM(order_value), 2) AS total_order_value,
    ROUND(AVG(order_value), 2) AS avg_order_value,
    ROUND(MIN(order_value), 2) AS min_order_value,
    ROUND(MAX(order_value), 2) AS max_order_value
FROM cleaned_orders_master
WHERE order_value IS NOT NULL;

-- Step 9.2: Delivered Orders Value Analysis

SELECT
    COUNT(*) AS delivered_orders,
    ROUND(SUM(order_value), 2) AS total_delivered_value,
    ROUND(AVG(order_value), 2) AS avg_delivered_order_value
FROM cleaned_orders_master
WHERE order_status = 'delivered'
  AND order_value IS NOT NULL;
  
  -- Step 10.1: Delivery Success Rate

SELECT
    COUNT(*) AS total_orders,

    SUM(
        CASE
            WHEN order_status = 'delivered' THEN 1
            ELSE 0
        END
    ) AS delivered_orders,

    ROUND(
        SUM(
            CASE
                WHEN order_status = 'delivered' THEN 1
                ELSE 0
            END
        ) * 100.0 / COUNT(*),
        2
    ) AS delivery_success_rate
FROM cleaned_orders_master;

-- Step 10.2: Classify Orders Using CASE WHEN

SELECT
    order_id,
    order_status,

    CASE
        WHEN order_status = 'delivered'
            THEN 'Completed'

        WHEN order_status IN ('canceled', 'unavailable')
            THEN 'Failed'

        ELSE 'In Progress'
    END AS order_category

FROM cleaned_orders_master
LIMIT 20;

-- Step 10.3: Count Orders by Category

SELECT
    CASE
        WHEN order_status = 'delivered'
            THEN 'Completed'

        WHEN order_status IN ('canceled', 'unavailable')
            THEN 'Failed'

        ELSE 'In Progress'
    END AS order_category,

    COUNT(*) AS total_orders

FROM cleaned_orders_master

GROUP BY order_category

ORDER BY total_orders DESC;


-- Step 11.1: Extract Year and Month

SELECT
    order_id,
    order_purchase_timestamp,

    YEAR(order_purchase_timestamp) AS order_year,

    MONTH(order_purchase_timestamp) AS order_month,

    MONTHNAME(order_purchase_timestamp) AS month_name

FROM cleaned_orders_master
LIMIT 10;

-- Step 11.2: Monthly Order Trend Analysis

SELECT
    YEAR(order_purchase_timestamp) AS order_year,
    MONTH(order_purchase_timestamp) AS order_month,
    MONTHNAME(order_purchase_timestamp) AS month_name,
    COUNT(*) AS total_orders

FROM cleaned_orders_master

GROUP BY
    YEAR(order_purchase_timestamp),
    MONTH(order_purchase_timestamp),
    MONTHNAME(order_purchase_timestamp)

ORDER BY
    order_year ASC,
    order_month ASC;
    
    -- Step 12.1: Monthly Sales Value Analysis

SELECT
    order_year_month,
    COUNT(*) AS total_orders,
    ROUND(SUM(order_value), 2) AS total_order_value,
    ROUND(AVG(order_value), 2) AS avg_order_value

FROM cleaned_orders_master

WHERE order_value IS NOT NULL

GROUP BY order_year_month

ORDER BY order_year_month ASC;

-- Step 12.2: Top 5 Months by Order Value

SELECT
    order_year_month,
    COUNT(*) AS total_orders,
    ROUND(SUM(order_value), 2) AS total_order_value,
    ROUND(AVG(order_value), 2) AS avg_order_value

FROM cleaned_orders_master

WHERE order_value IS NOT NULL

GROUP BY order_year_month

ORDER BY total_order_value DESC

LIMIT 5;

-- Step 13.1: Total Orders vs Unique Customers

SELECT
    COUNT(*) AS total_orders,
    COUNT(DISTINCT customer_unique_id) AS unique_customers,
    ROUND(
        COUNT(*) * 1.0 / COUNT(DISTINCT customer_unique_id),
        2
    ) AS avg_orders_per_customer

FROM cleaned_orders_master;