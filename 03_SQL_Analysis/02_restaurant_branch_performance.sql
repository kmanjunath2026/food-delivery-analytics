/* =====================================================================
   DASHBOARD 2 : RESTAURANT & BRANCH PERFORMANCE
   Business question: Which restaurants / branches perform best,
                      which need attention, and why?
   Concepts used: JOINs, GROUP BY, HAVING, CTEs, ranking window functions
                  (RANK, DENSE_RANK, ROW_NUMBER with PARTITION BY),
                  CASE WHEN, correlated comparison with averages
   ===================================================================== */
USE food_delivery_db;

-- Q1. Branch league table: one row per branch with all KPIs + ranks
WITH branch_kpi AS (
    SELECT
        r.branch_id,
        r.branch_name,
        r.city,
        r.cuisine,
        r.price_category,
        COUNT(*)                                                                 AS total_orders,
        SUM(CASE WHEN o.order_status = 'Delivered' THEN 1 ELSE 0 END)           AS delivered_orders,
        SUM(CASE WHEN o.order_status = 'Delivered' THEN o.total_amount ELSE 0 END) AS revenue,
        ROUND(100 * SUM(CASE WHEN o.order_status = 'Cancelled' THEN 1 ELSE 0 END) / COUNT(*), 2) AS cancel_rate_pct,
        ROUND(AVG(o.delivery_time_min), 1)                                       AS avg_delivery_min,
        ROUND(AVG(o.customer_rating), 2)                                         AS avg_rating
    FROM orders o
    JOIN restaurants r ON o.branch_id = r.branch_id
    GROUP BY r.branch_id, r.branch_name, r.city, r.cuisine, r.price_category
)
SELECT
    branch_id, branch_name, city, cuisine, price_category,
    total_orders,
    ROUND(revenue, 2)                                   AS revenue,
    ROUND(revenue / delivered_orders, 2)                AS aov,
    cancel_rate_pct, avg_delivery_min, avg_rating,
    RANK()       OVER (ORDER BY revenue DESC)                      AS overall_revenue_rank,
    DENSE_RANK() OVER (PARTITION BY city ORDER BY revenue DESC)    AS rank_in_city
FROM branch_kpi
ORDER BY overall_revenue_rank;


-- Q2. Top 10 branches by revenue
SELECT
    r.branch_name,
    r.city,
    ROUND(SUM(o.total_amount), 2) AS revenue,
    COUNT(*)                      AS delivered_orders
FROM orders o
JOIN restaurants r ON o.branch_id = r.branch_id
WHERE o.order_status = 'Delivered'
GROUP BY r.branch_name, r.city
ORDER BY revenue DESC
LIMIT 10;


-- Q3. Top 3 branches in EVERY city (ROW_NUMBER + PARTITION BY)
WITH ranked AS (
    SELECT
        r.city,
        r.branch_name,
        SUM(o.total_amount) AS revenue,
        ROW_NUMBER() OVER (PARTITION BY r.city ORDER BY SUM(o.total_amount) DESC) AS rn
    FROM orders o
    JOIN restaurants r ON o.branch_id = r.branch_id
    WHERE o.order_status = 'Delivered'
    GROUP BY r.city, r.branch_name
)
SELECT city, rn AS city_rank, branch_name, ROUND(revenue, 2) AS revenue
FROM ranked
WHERE rn <= 3
ORDER BY city, rn;


-- Q4. Watch-list: branches with low rating OR high cancellations (HAVING)
SELECT
    r.branch_name,
    r.city,
    COUNT(*)                                                                    AS total_orders,
    ROUND(AVG(o.customer_rating), 2)                                            AS avg_rating,
    ROUND(100 * SUM(CASE WHEN o.order_status = 'Cancelled' THEN 1 ELSE 0 END) / COUNT(*), 2) AS cancel_rate_pct,
    ROUND(AVG(o.delivery_time_min), 1)                                          AS avg_delivery_min
FROM orders o
JOIN restaurants r ON o.branch_id = r.branch_id
GROUP BY r.branch_name, r.city
HAVING avg_rating < 3.8 OR cancel_rate_pct > 8
ORDER BY avg_rating;


-- Q5. Restaurant brand performance (all branches combined)
SELECT
    r.restaurant_name,
    COUNT(DISTINCT r.branch_id)                     AS branches,
    COUNT(*)                                        AS delivered_orders,
    ROUND(SUM(o.total_amount), 2)                   AS revenue,
    ROUND(SUM(o.total_amount) / COUNT(DISTINCT r.branch_id), 2) AS revenue_per_branch,
    ROUND(AVG(o.total_amount), 2)                   AS aov,
    ROUND(AVG(o.customer_rating), 2)                AS avg_rating
FROM orders o
JOIN restaurants r ON o.branch_id = r.branch_id
WHERE o.order_status = 'Delivered'
GROUP BY r.restaurant_name
ORDER BY revenue DESC;


-- Q6. Cuisine revenue share
SELECT
    r.cuisine,
    COUNT(*)                        AS delivered_orders,
    ROUND(SUM(o.total_amount), 2)   AS revenue,
    ROUND(100 * SUM(o.total_amount) / SUM(SUM(o.total_amount)) OVER (), 2) AS revenue_share_pct,
    ROUND(AVG(o.total_amount), 2)   AS aov
FROM orders o
JOIN restaurants r ON o.branch_id = r.branch_id
WHERE o.order_status = 'Delivered'
GROUP BY r.cuisine
ORDER BY revenue DESC;


-- Q7. City comparison: number of branches and revenue per branch
SELECT
    r.city,
    COUNT(DISTINCT r.branch_id)                                  AS branches,
    ROUND(SUM(o.total_amount), 2)                                AS revenue,
    ROUND(SUM(o.total_amount) / COUNT(DISTINCT r.branch_id), 2)  AS revenue_per_branch,
    ROUND(AVG(o.delivery_time_min), 1)                           AS avg_delivery_min
FROM orders o
JOIN restaurants r ON o.branch_id = r.branch_id
WHERE o.order_status = 'Delivered'
GROUP BY r.city
ORDER BY revenue_per_branch DESC;


-- Q8. Price category: volume vs value
SELECT
    r.price_category,
    COUNT(*)                         AS delivered_orders,
    ROUND(AVG(o.total_amount), 2)    AS aov,
    ROUND(SUM(o.total_amount), 2)    AS revenue,
    ROUND(AVG(o.customer_rating), 2) AS avg_rating
FROM orders o
JOIN restaurants r ON o.branch_id = r.branch_id
WHERE o.order_status = 'Delivered'
GROUP BY r.price_category
ORDER BY aov;


-- Q9. Does delivery time affect rating?
SELECT
    delivery_time_band,
    COUNT(*)                       AS rated_orders,
    ROUND(AVG(customer_rating), 2) AS avg_rating
FROM orders
WHERE order_status = 'Delivered' AND customer_rating IS NOT NULL
GROUP BY delivery_time_band
ORDER BY MIN(delivery_time_min);


-- Q10. Branches rated ABOVE their own city's average (CTE + JOIN on averages)
WITH branch_rating AS (
    SELECT r.branch_name, r.city, AVG(o.customer_rating) AS branch_avg
    FROM orders o JOIN restaurants r ON o.branch_id = r.branch_id
    GROUP BY r.branch_name, r.city
),
city_rating AS (
    SELECT r.city, AVG(o.customer_rating) AS city_avg
    FROM orders o JOIN restaurants r ON o.branch_id = r.branch_id
    GROUP BY r.city
)
SELECT b.city, b.branch_name, ROUND(b.branch_avg, 2) AS branch_avg, ROUND(c.city_avg, 2) AS city_avg
FROM branch_rating b
JOIN city_rating c ON b.city = c.city
WHERE b.branch_avg > c.city_avg
ORDER BY b.city, b.branch_avg DESC;


-- Q11. Branch growth: 2025 revenue vs 2024 revenue
SELECT
    r.branch_name,
    r.city,
    ROUND(SUM(CASE WHEN o.order_year = 2024 THEN o.total_amount ELSE 0 END), 2) AS revenue_2024,
    ROUND(SUM(CASE WHEN o.order_year = 2025 THEN o.total_amount ELSE 0 END), 2) AS revenue_2025,
    ROUND(100 * (SUM(CASE WHEN o.order_year = 2025 THEN o.total_amount ELSE 0 END)
               - SUM(CASE WHEN o.order_year = 2024 THEN o.total_amount ELSE 0 END))
               / NULLIF(SUM(CASE WHEN o.order_year = 2024 THEN o.total_amount ELSE 0 END), 0), 2) AS growth_pct
FROM orders o
JOIN restaurants r ON o.branch_id = r.branch_id
WHERE o.order_status = 'Delivered'
GROUP BY r.branch_name, r.city
ORDER BY growth_pct DESC;
