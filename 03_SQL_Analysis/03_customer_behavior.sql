/* =====================================================================
   DASHBOARD 3 : CUSTOMER BEHAVIOR ANALYSIS
   Business question: Who are our customers, how often and when do they
                      order, and which customers drive revenue?
   Concepts used: CTEs, CASE segmentation, NTILE, ROW_NUMBER,
                  LEFT JOIN / NOT EXISTS, DATEDIFF, subqueries
   Segment rules (delivered orders in 2 years):
       1 = One-time | 2-3 = Occasional | 4-7 = Regular | 8-14 = Loyal | 15+ = Champion
   ===================================================================== */
USE food_delivery_db;

-- Q1. Customer summary table (one row per customer) + segment
WITH customer_summary AS (
    SELECT
        customer_id,
        COUNT(*)                         AS orders,
        SUM(total_amount)                AS total_spend,
        AVG(total_amount)                AS avg_order_value,
        MIN(order_datetime)              AS first_order,
        MAX(order_datetime)              AS last_order,
        DATEDIFF('2026-01-01', MAX(order_datetime)) AS recency_days
    FROM orders
    WHERE order_status = 'Delivered'
    GROUP BY customer_id
)
SELECT
    cs.*,
    c.city, c.age_group, c.membership_type,
    CASE
        WHEN cs.orders = 1               THEN 'One-time'
        WHEN cs.orders BETWEEN 2 AND 3   THEN 'Occasional'
        WHEN cs.orders BETWEEN 4 AND 7   THEN 'Regular'
        WHEN cs.orders BETWEEN 8 AND 14  THEN 'Loyal'
        ELSE 'Champion'
    END AS segment
FROM customer_summary cs
JOIN customers c ON cs.customer_id = c.customer_id
ORDER BY total_spend DESC
LIMIT 20;


-- Q2. Segment summary: share of customers vs share of revenue
WITH customer_summary AS (
    SELECT customer_id, COUNT(*) AS orders, SUM(total_amount) AS total_spend
    FROM orders
    WHERE order_status = 'Delivered'
    GROUP BY customer_id
),
segmented AS (
    SELECT *,
        CASE
            WHEN orders = 1              THEN '1. One-time'
            WHEN orders BETWEEN 2 AND 3  THEN '2. Occasional'
            WHEN orders BETWEEN 4 AND 7  THEN '3. Regular'
            WHEN orders BETWEEN 8 AND 14 THEN '4. Loyal'
            ELSE '5. Champion'
        END AS segment
    FROM customer_summary
)
SELECT
    segment,
    COUNT(*)                                                    AS customers,
    ROUND(100 * COUNT(*) / SUM(COUNT(*)) OVER (), 2)            AS customer_pct,
    ROUND(SUM(total_spend), 2)                                  AS revenue,
    ROUND(100 * SUM(total_spend) / SUM(SUM(total_spend)) OVER (), 2) AS revenue_pct,
    ROUND(AVG(total_spend), 2)                                  AS avg_spend_per_customer
FROM segmented
GROUP BY segment
ORDER BY segment;


-- Q3. Pareto check with NTILE: revenue share of each 20% customer group
WITH spend AS (
    SELECT customer_id, SUM(total_amount) AS total_spend
    FROM orders
    WHERE order_status = 'Delivered'
    GROUP BY customer_id
),
quintiles AS (
    SELECT *, NTILE(5) OVER (ORDER BY total_spend DESC) AS spend_group   -- 1 = top 20%
    FROM spend
)
SELECT
    spend_group,
    COUNT(*)                                                          AS customers,
    ROUND(SUM(total_spend), 2)                                        AS revenue,
    ROUND(100 * SUM(total_spend) / SUM(SUM(total_spend)) OVER (), 2)  AS revenue_pct
FROM quintiles
GROUP BY spend_group
ORDER BY spend_group;


-- Q4. Repeat customer rate
SELECT
    COUNT(*)                                                AS ordering_customers,
    SUM(CASE WHEN orders >= 2 THEN 1 ELSE 0 END)            AS repeat_customers,
    ROUND(100 * SUM(CASE WHEN orders >= 2 THEN 1 ELSE 0 END) / COUNT(*), 2) AS repeat_rate_pct
FROM (
    SELECT customer_id, COUNT(*) AS orders
    FROM orders
    WHERE order_status = 'Delivered'
    GROUP BY customer_id
) t;


-- Q5. Popular ordering periods: meal slot
SELECT
    meal_slot,
    COUNT(*)                                          AS total_orders,
    ROUND(100 * COUNT(*) / SUM(COUNT(*)) OVER (), 2)  AS share_pct,
    ROUND(AVG(CASE WHEN order_status = 'Delivered' THEN total_amount END), 2) AS aov
FROM orders
GROUP BY meal_slot
ORDER BY total_orders DESC;


-- Q6. Hour x day matrix (use it for a heatmap)
SELECT
    order_hour,
    SUM(CASE WHEN day_name = 'Monday'    THEN 1 ELSE 0 END) AS Mon,
    SUM(CASE WHEN day_name = 'Tuesday'   THEN 1 ELSE 0 END) AS Tue,
    SUM(CASE WHEN day_name = 'Wednesday' THEN 1 ELSE 0 END) AS Wed,
    SUM(CASE WHEN day_name = 'Thursday'  THEN 1 ELSE 0 END) AS Thu,
    SUM(CASE WHEN day_name = 'Friday'    THEN 1 ELSE 0 END) AS Fri,
    SUM(CASE WHEN day_name = 'Saturday'  THEN 1 ELSE 0 END) AS Sat,
    SUM(CASE WHEN day_name = 'Sunday'    THEN 1 ELSE 0 END) AS Sun,
    COUNT(*) AS total
FROM orders
GROUP BY order_hour
ORDER BY order_hour;


-- Q7. Top 3 cuisines for each age group (ROW_NUMBER + PARTITION BY)
WITH age_cuisine AS (
    SELECT
        c.age_group,
        r.cuisine,
        COUNT(*) AS orders,
        ROW_NUMBER() OVER (PARTITION BY c.age_group ORDER BY COUNT(*) DESC) AS rn
    FROM orders o
    JOIN customers   c ON o.customer_id = c.customer_id
    JOIN restaurants r ON o.branch_id   = r.branch_id
    GROUP BY c.age_group, r.cuisine
)
SELECT age_group, rn AS cuisine_rank, cuisine, orders
FROM age_cuisine
WHERE rn <= 3
ORDER BY age_group, rn;


-- Q8. Gold members vs Regular members
SELECT
    c.membership_type,
    COUNT(DISTINCT o.customer_id)                                AS customers,
    ROUND(COUNT(*) / COUNT(DISTINCT o.customer_id), 2)           AS orders_per_customer,
    ROUND(SUM(o.total_amount) / COUNT(DISTINCT o.customer_id), 2) AS spend_per_customer,
    ROUND(AVG(o.total_amount), 2)                                AS aov
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
WHERE o.order_status = 'Delivered'
GROUP BY c.membership_type;


-- Q9. Age group and gender profile
SELECT
    c.age_group,
    COUNT(DISTINCT o.customer_id)                                AS customers,
    ROUND(COUNT(*) / COUNT(DISTINCT o.customer_id), 2)           AS orders_per_customer,
    ROUND(SUM(o.total_amount) / COUNT(DISTINCT o.customer_id), 2) AS spend_per_customer
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
WHERE o.order_status = 'Delivered'
GROUP BY c.age_group
ORDER BY c.age_group;


-- Q10. New vs returning customers per month
WITH first_order AS (
    SELECT customer_id, MIN(order_month) AS first_month
    FROM orders
    WHERE order_status = 'Delivered'
    GROUP BY customer_id
)
SELECT
    o.order_month,
    COUNT(DISTINCT CASE WHEN o.order_month =  f.first_month THEN o.customer_id END) AS new_customers,
    COUNT(DISTINCT CASE WHEN o.order_month <> f.first_month THEN o.customer_id END) AS returning_customers
FROM orders o
JOIN first_order f ON o.customer_id = f.customer_id
WHERE o.order_status = 'Delivered'
GROUP BY o.order_month
ORDER BY o.order_month;


-- Q11. Registered customers who never received an order (LEFT JOIN ... IS NULL)
SELECT
    c.acquisition_channel,
    COUNT(*) AS inactive_customers
FROM customers c
LEFT JOIN orders o
       ON c.customer_id = o.customer_id
      AND o.order_status = 'Delivered'
WHERE o.order_id IS NULL
GROUP BY c.acquisition_channel
ORDER BY inactive_customers DESC;


-- Q12. Preferred payment method of each customer segment
WITH seg AS (
    SELECT customer_id,
        CASE
            WHEN COUNT(*) = 1              THEN '1. One-time'
            WHEN COUNT(*) BETWEEN 2 AND 3  THEN '2. Occasional'
            WHEN COUNT(*) BETWEEN 4 AND 7  THEN '3. Regular'
            WHEN COUNT(*) BETWEEN 8 AND 14 THEN '4. Loyal'
            ELSE '5. Champion'
        END AS segment
    FROM orders
    WHERE order_status = 'Delivered'
    GROUP BY customer_id
)
SELECT
    s.segment,
    o.payment_method,
    COUNT(*) AS orders,
    ROUND(100 * COUNT(*) / SUM(COUNT(*)) OVER (PARTITION BY s.segment), 2) AS pct_within_segment
FROM orders o
JOIN seg s ON o.customer_id = s.customer_id
WHERE o.order_status = 'Delivered'
GROUP BY s.segment, o.payment_method
ORDER BY s.segment, orders DESC;
