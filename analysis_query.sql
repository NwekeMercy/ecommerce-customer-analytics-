--Q1:Which acquisition month has the best customers?
CREATE TEMP TABLE customer_cohorts AS
SELECT 
    c.customer_id,
    c.email,
    DATE_TRUNC('month', c.acquisition_date)::DATE AS cohort_month,
    TO_CHAR(c.acquisition_date, 'YYYY-MM') AS cohort_label,  -- Much better!
    COUNT(o.order_id) AS total_orders,
    COALESCE(SUM(o.order_total), 0) AS lifetime_value,
    COALESCE(AVG(o.order_total), 0) AS avg_order_value,
    MAX(o.order_date) AS last_purchase_date,
    EXTRACT(DAY FROM AGE(MAX(o.order_date), c.acquisition_date)) AS days_to_last_purchase
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id 
    AND o.status = 'completed'
GROUP BY c.customer_id, c.email, cohort_month, cohort_label;

-- View the cohorts
SELECT 
    cohort_label,
    COUNT(*) AS customers_acquired,
    ROUND(AVG(total_orders), 2) AS avg_orders_per_customer,
    ROUND(SUM(lifetime_value), 2) AS cohort_ltv,
    ROUND(AVG(lifetime_value), 2) AS avg_ltv_per_customer
FROM customer_cohorts
GROUP BY cohort_label
ORDER BY cohort_label;

--another method  instead of crating a temp table
WITH customer_cohorts AS (
    SELECT 
        c.customer_id,
        c.email,
        DATE_TRUNC('month', c.acquisition_date)::DATE AS cohort_month,
        TO_CHAR(c.acquisition_date, 'YYYY-MM') AS cohort_label,
        COUNT(o.order_id) AS total_orders,
        COALESCE(SUM(o.order_total), 0) AS lifetime_value,
        COALESCE(AVG(o.order_total), 0) AS avg_order_value,
        MAX(o.order_date) AS last_purchase_date,
        (MAX(o.order_date) - c.acquisition_date)::INT AS days_to_last_purchase  -- FIXED!
    FROM customers c
    LEFT JOIN orders o ON c.customer_id = o.customer_id 
        AND o.status = 'completed'
    GROUP BY c.customer_id, c.email, c.acquisition_date, DATE_TRUNC('month', c.acquisition_date)
)
SELECT 
    cohort_label,
    COUNT(*) AS customers_acquired,
    ROUND(AVG(total_orders), 2) AS avg_orders_per_customer,
    ROUND(SUM(lifetime_value), 2) AS cohort_ltv,
    ROUND(AVG(lifetime_value), 2) AS avg_ltv_per_customer
FROM customer_cohorts
GROUP BY cohort_label
ORDER BY cohort_label;

--Q2:what percentage of customers stopped buying?
-- Define churn as no purchase in last 90 days (from today: 2026-05-01)
CREATE TEMP TABLE churn_analysis AS
SELECT 
    c.customer_id,
    c.email,
    c.acquisition_date,
    MAX(o.order_date) AS last_purchase_date,
    ('2026-05-01'::DATE - MAX(o.order_date)::DATE) AS days_since_purchase,
    CASE 
        WHEN MAX(o.order_date) IS NULL THEN 'Never Purchased'
        WHEN ('2026-05-01'::DATE - MAX(o.order_date)::DATE) > 90 THEN 'Churned'
        WHEN ('2026-05-01'::DATE - MAX(o.order_date)::DATE) > 30 THEN 'At Risk'
        ELSE 'Active'
    END AS customer_status,
    COUNT(o.order_id) AS lifetime_orders,
    COALESCE(SUM(o.order_total), 0) AS lifetime_value
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id 
    AND o.status = 'completed'
GROUP BY c.customer_id, c.email, c.acquisition_date;

SELECT 
    customer_status,
    COUNT(*) AS num_customers,
    ROUND((COUNT(*) * 100.0 / (SELECT COUNT(*) FROM customers))::NUMERIC, 2) AS pct_of_total,
    ROUND(AVG(lifetime_orders)::NUMERIC, 2) AS avg_orders,
    ROUND(AVG(lifetime_value)::NUMERIC, 2) AS avg_ltv
FROM churn_analysis
GROUP BY customer_status
ORDER BY num_customers DESC;

--Q3:how much does each customer spend total?
CREATE TEMP TABLE customer_value_segments AS
SELECT 
    c.customer_id,
    c.email,
    COUNT(o.order_id) AS order_count,
    COALESCE(SUM(o.order_total), 0) AS lifetime_value,
    COALESCE(AVG(o.order_total), 0) AS avg_order_value,
    MAX(o.order_date) AS last_purchase_date,
    -- Segment into quartiles
    NTILE(4) OVER(ORDER BY COALESCE(SUM(o.order_total), 0) DESC) AS ltv_quartile
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id 
    AND o.status = 'completed'
GROUP BY c.customer_id, c.email;

-- Customer segments summary
SELECT 
    CASE ltv_quartile
        WHEN 1 THEN 'VIP (Top 25%)'
        WHEN 2 THEN 'High Value (50-75%)'
        WHEN 3 THEN 'Medium Value (25-50%)'
        WHEN 4 THEN 'Low Value (Bottom 25%)'
    END AS segment,
    COUNT(*) AS num_customers,
    ROUND(MIN(lifetime_value)::NUMERIC, 2) AS min_ltv,
    ROUND(AVG(lifetime_value)::NUMERIC, 2) AS avg_ltv,
    ROUND(MAX(lifetime_value)::NUMERIC, 2) AS max_ltv,
    ROUND(SUM(lifetime_value)::NUMERIC, 2) AS segment_total_ltv
FROM customer_value_segments
GROUP BY ltv_quartile
ORDER BY ltv_quartile;


--Q4: Build cohort retention table
CREATE TEMP TABLE cohort_retention AS
SELECT 
    DATE_TRUNC('month', c.acquisition_date)::DATE AS cohort_month,
    DATE_TRUNC('month', o.order_date)::DATE AS purchase_month,
    COUNT(DISTINCT c.customer_id) AS returning_customers
FROM customers c
INNER JOIN orders o ON c.customer_id = o.customer_id
    AND o.status = 'completed'
    AND o.order_date >= c.acquisition_date
GROUP BY cohort_month, purchase_month;

-- Retention rate by month after acquisition
-- PostgreSQL: (date1 - date2) / INTERVAL '1 month' for months difference
SELECT 
    cohort_month,
    (purchase_month - cohort_month)::INT AS months_after_acquisition,
    returning_customers,
    -- What % of original cohort?
    ROUND(
        (returning_customers * 100.0 / MAX(returning_customers) OVER(PARTITION BY cohort_month))::NUMERIC,
        2
    ) AS retention_rate
FROM cohort_retention
ORDER BY cohort_month, months_after_acquisition;


--Q5:what product sells together?
-- Product pairs analysis
CREATE TEMP TABLE product_pairs AS
SELECT 
    oi1.product_id AS product_1,
    p1.product_name AS product_1_name,
    p1.category AS category_1,
    oi2.product_id AS product_2,
    p2.product_name AS product_2_name,
    p2.category AS category_2,
    COUNT(DISTINCT oi1.order_id) AS times_bought_together
FROM order_items oi1
JOIN order_items oi2 ON oi1.order_id = oi2.order_id 
    AND oi1.product_id < oi2.product_id
JOIN products p1 ON oi1.product_id = p1.product_id
JOIN products p2 ON oi2.product_id = p2.product_id
GROUP BY oi1.product_id, p1.product_name, p1.category, 
         oi2.product_id, p2.product_name, p2.category;

-- Top product combinations
SELECT 
    product_1_name,
    product_2_name,
    category_1,
    category_2,
    times_bought_together
FROM product_pairs
ORDER BY times_bought_together DESC
LIMIT 10;

--Q6:customer segments
--who are High-value Vs at-risk customers?
CREATE TEMP TABLE customer_risk_analysis AS
SELECT 
    c.customer_id,
    c.email,
    c.first_name || ' ' || c.last_name AS customer_name,
    COUNT(o.order_id) AS lifetime_orders,
    COALESCE(SUM(o.order_total), 0) AS lifetime_value,
    (MAX(o.order_date) - c.acquisition_date)::INT AS customer_age_days,
    ('2024-05-01'::DATE - MAX(o.order_date))::INT AS days_since_purchase,
    CASE 
        -- High value & active = VIP
        WHEN COALESCE(SUM(o.order_total), 0) > 300 
         AND ('2024-05-01'::DATE - MAX(o.order_date)) < 30
        THEN 'VIP - Nurture'
        
        -- High value but inactive = At Risk
        WHEN COALESCE(SUM(o.order_total), 0) > 300 
         AND ('2024-05-01'::DATE - MAX(o.order_date)) > 90
        THEN 'At Risk - Win Back'     
        
        -- Low value & inactive = Churn
        WHEN COALESCE(SUM(o.order_total), 0) < 100 
         AND ('2024-05-01'::DATE - MAX(o.order_date)) > 90
        THEN 'Churned - Low Priority'
        
        -- Medium value, active = Grow
        WHEN ('2024-05-01'::DATE - MAX(o.order_date)) < 60
        THEN 'Growing - Increase AOV'
        
        ELSE 'Watch'
    END AS risk_segment
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id 
    AND o.status = 'completed'
GROUP BY c.customer_id, c.email, c.first_name, c.last_name, c.acquisition_date;


-- Segment summary with action items
SELECT 
    risk_segment,
    COUNT(*) AS num_customers,
    ROUND(AVG(lifetime_value)::NUMERIC, 2) AS avg_ltv,
    ROUND(AVG(lifetime_orders)::NUMERIC, 2) AS avg_orders,
    ROUND(AVG(days_since_purchase)::NUMERIC, 0) AS avg_days_since_purchase
FROM customer_risk_analysis
GROUP BY risk_segment
ORDER BY avg_ltv DESC;


--Summary Dashboard Query
SELECT 
    'Total Customers' AS metric,
    COUNT(DISTINCT c.customer_id)::TEXT AS value
FROM customers c

UNION ALL

SELECT 
    'Total Revenue',
    ROUND(COALESCE(SUM(o.order_total), 0)::NUMERIC, 2)::TEXT
FROM orders o
WHERE status = 'completed'

UNION ALL

SELECT 
    'Average Customer LTV',
    ROUND(
        (COALESCE(SUM(o.order_total), 0) / COUNT(DISTINCT c.customer_id))::NUMERIC,
        2
    )::TEXT
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id 
    AND o.status = 'completed'

UNION ALL

SELECT 
    'Repeat Purchase Rate',
    ROUND(
        (COUNT(DISTINCT CASE WHEN order_count > 1 THEN customer_id END) * 100.0 
        / COUNT(DISTINCT customer_id))::NUMERIC,
        2
    )::TEXT || '%'
FROM (
    SELECT c.customer_id, COUNT(o.order_id) AS order_count
    FROM customers c
    LEFT JOIN orders o ON c.customer_id = o.customer_id 
        AND o.status = 'completed'
    GROUP BY c.customer_id
) AS customer_orders

UNION ALL

SELECT 
    'Churn Rate (90+ days)',
    ROUND(
        (COUNT(*) * 100.0 / (SELECT COUNT(*) FROM customers))::NUMERIC,
        2
    )::TEXT || '%'
FROM (
    SELECT c.customer_id
    FROM customers c
    LEFT JOIN orders o ON c.customer_id = o.customer_id 
        AND o.status = 'completed'
    GROUP BY c.customer_id
    HAVING MAX(o.order_date) IS NULL 
        OR ('2024-05-01'::DATE - MAX(o.order_date)) > 90
) AS churned_customers;