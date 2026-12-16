/* =====================================================================
   DASHBOARD 1 : EXECUTIVE OVERVIEW
   Business question: How is the business doing overall, and how is it trending?
   KPI rules: Revenue = SUM(total_amount) of Delivered orders only
              AOV     = Revenue / Delivered orders
   Concepts used: aggregate functions, CASE WHEN, GROUP BY, CTEs,
                  window functions (LAG, SUM() OVER), subqueries
   ===================================================================== */
USE food_delivery_db;

-- Q1. Headline KPIs (the KPI cards at the top of the dashboard)
SELECT
    COUNT(*)                                                         AS total_orders,
    SUM(CASE WHEN order_status = 'Delivered' THEN 1 ELSE 0 END)      AS delivered_orders,
    ROUND(SUM(CASE WHEN order_status = 'Delivered' THEN total_amount ELSE 0 END), 2) AS total_revenue,
    ROUND(SUM(CASE WHEN order_status = 'Delivered' THEN total_amount ELSE 0 END)
          / SUM(CASE WHEN order_status = 'Delivered' THEN 1 ELSE 0 END), 2)          AS avg_order_value,
    ROUND(100 * SUM(CASE WHEN order_status = 'Delivered' THEN 1 ELSE 0 END) / COUNT(*), 2) AS completion_rate_pct,
    ROUND(100 * SUM(CASE WHEN order_status = 'Cancelled' THEN 1 ELSE 0 END) / COUNT(*), 2) AS cancellation_rate_pct,
    ROUND(AVG(delivery_time_min), 1)                                 AS avg_delivery_time_min,
    ROUND(AVG(customer_rating), 2)                                   AS avg_rating,
    COUNT(DISTINCT customer_id)                                      AS active_customers
FROM orders;


-- Q2. Year-over-year growth (CTE + LAG window function)
WITH yearly AS (
    SELECT
        order_year,
        COUNT(*) AS total_orders,
        SUM(CASE WHEN order_status = 'Delivered' THEN total_amount ELSE 0 END) AS revenue
    FROM orders
    GROUP BY order_year
)
SELECT
    order_year,
    total_orders,
    ROUND(revenue, 2) AS revenue,
    ROUND(100 * (total_orders - LAG(total_orders) OVER (ORDER BY order_year))
          / LAG(total_orders) OVER (ORDER BY order_year), 2) AS orders_growth_pct,
    ROUND(100 * (revenue - LAG(revenue) OVER (ORDER BY order_year))
          / LAG(revenue) OVER (ORDER BY order_year), 2)      AS revenue_growth_pct
FROM yearly
ORDER BY order_year;


-- Q3. Monthly trend with month-over-month growth and running (cumulative) revenue
WITH monthly AS (
    SELECT
        order_month,
        COUNT(*) AS total_orders,
        SUM(CASE WHEN order_status = 'Delivered' THEN 1 ELSE 0 END)            AS delivered_orders,
        SUM(CASE WHEN order_status = 'Delivered' THEN total_amount ELSE 0 END) AS revenue
    FROM orders
    GROUP BY order_month
)
SELECT
    order_month,
    total_orders,
    ROUND(revenue, 2)                                         AS revenue,
    ROUND(revenue / delivered_orders, 2)                      AS aov,
    ROUND(100 * (revenue - LAG(revenue) OVER (ORDER BY order_month))
          / LAG(revenue) OVER (ORDER BY order_month), 2)      AS revenue_mom_pct,
    ROUND(SUM(revenue) OVER (ORDER BY order_month), 2)        AS cumulative_revenue
FROM monthly
ORDER BY order_month;


-- Q4. Seasonality: orders per calendar month, 2024 vs 2025 side by side (conditional aggregation)
SELECT
    month_name,
    SUM(CASE WHEN order_year = 2024 THEN 1 ELSE 0 END) AS orders_2024,
    SUM(CASE WHEN order_year = 2025 THEN 1 ELSE 0 END) AS orders_2025,
    ROUND(100 * (SUM(CASE WHEN order_year = 2025 THEN 1 ELSE 0 END)
               - SUM(CASE WHEN order_year = 2024 THEN 1 ELSE 0 END))
               / SUM(CASE WHEN order_year = 2024 THEN 1 ELSE 0 END), 2) AS growth_pct
FROM orders
GROUP BY month_name
ORDER BY MIN(MONTH(order_datetime));


-- Q5. Day of week: average orders per day (orders / number of such days)
SELECT
    day_name,
    COUNT(*)                                            AS total_orders,
    COUNT(DISTINCT order_date)                          AS number_of_days,
    ROUND(COUNT(*) / COUNT(DISTINCT order_date), 1)     AS avg_orders_per_day,
    ROUND(SUM(CASE WHEN order_status = 'Delivered' THEN total_amount ELSE 0 END), 2) AS revenue
FROM orders
GROUP BY day_name
ORDER BY avg_orders_per_day DESC;


-- Q6. Weekend vs weekday
SELECT
    is_weekend,
    ROUND(COUNT(*) / COUNT(DISTINCT order_date), 1) AS avg_orders_per_day,
    ROUND(AVG(CASE WHEN order_status = 'Delivered' THEN total_amount END), 2) AS aov
FROM orders
GROUP BY is_weekend;


-- Q7. City performance with revenue share (JOIN + window SUM() OVER ())
SELECT
    r.city,
    COUNT(*) AS total_orders,
    ROUND(SUM(CASE WHEN o.order_status = 'Delivered' THEN o.total_amount ELSE 0 END), 2) AS revenue,
    ROUND(100 * SUM(CASE WHEN o.order_status = 'Delivered' THEN o.total_amount ELSE 0 END)
          / SUM(SUM(CASE WHEN o.order_status = 'Delivered' THEN o.total_amount ELSE 0 END)) OVER (), 2) AS revenue_share_pct,
    ROUND(AVG(CASE WHEN o.order_status = 'Delivered' THEN o.total_amount END), 2) AS aov,
    ROUND(100 * SUM(CASE WHEN o.order_status = 'Delivered' THEN 1 ELSE 0 END) / COUNT(*), 2) AS completion_rate_pct,
    ROUND(AVG(o.customer_rating), 2) AS avg_rating
FROM orders o
JOIN restaurants r ON o.branch_id = r.branch_id
GROUP BY r.city
ORDER BY revenue DESC;


-- Q8. Payment method mix and cancellation rate
SELECT
    payment_method,
    COUNT(*) AS total_orders,
    ROUND(100 * COUNT(*) / (SELECT COUNT(*) FROM orders), 2) AS share_pct,
    ROUND(100 * SUM(CASE WHEN order_status = 'Cancelled' THEN 1 ELSE 0 END) / COUNT(*), 2) AS cancellation_rate_pct
FROM orders
GROUP BY payment_method
ORDER BY total_orders DESC;


-- Q9. Why are orders cancelled?
SELECT
    cancellation_reason,
    COUNT(*) AS cancelled_orders,
    ROUND(100 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS pct_of_cancellations
FROM orders
WHERE order_status = 'Cancelled'
GROUP BY cancellation_reason
ORDER BY cancelled_orders DESC;


-- Q10. Coupon usage and discount cost
SELECT
    coupon_used,
    COUNT(*) AS delivered_orders,
    ROUND(AVG(total_amount), 2)    AS aov,
    ROUND(SUM(discount_amount), 2) AS total_discount
FROM orders
WHERE order_status = 'Delivered'
GROUP BY coupon_used;


-- Q11. Best and worst revenue month (CTE used twice)
WITH monthly AS (
    SELECT order_month,
           ROUND(SUM(CASE WHEN order_status = 'Delivered' THEN total_amount ELSE 0 END), 2) AS revenue
    FROM orders
    GROUP BY order_month
)
SELECT 'Best month' AS label, order_month, revenue
FROM monthly
WHERE revenue = (SELECT MAX(revenue) FROM monthly)
UNION ALL
SELECT 'Worst month', order_month, revenue
FROM monthly
WHERE revenue = (SELECT MIN(revenue) FROM monthly);
