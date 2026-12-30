-- 01. Spot duplicate category labels
-- Grouping by both channel and status creates one row per combination. Show both labels so each total can be understood.
SELECT channel, status, COUNT(*) AS order_count
FROM #case_orders
GROUP BY channel, status
ORDER BY channel, status;
GO

-- 02. Explain a phantom payment count
-- A left join produces one placeholder row for order 110. COUNT(*) counts it, but COUNT(event_id) only counts real payment events.
SELECT o.order_id, COUNT(*) AS joined_rows, COUNT(p.event_id) AS capture_events
FROM #case_orders AS o
LEFT JOIN #case_payments AS p ON p.order_id = o.order_id AND p.event_type = 'Capture'
WHERE o.order_id IN (101, 110)
GROUP BY o.order_id
ORDER BY o.order_id;
GO

-- 03. Show what a misplaced filter hides
-- A WHERE filter on the payment side removes the unmatched order. Put the capture filter in ON to keep unpaid orders in the report.
SELECT 'Filter in ON' AS filter_position, COUNT(DISTINCT o.order_id) AS orders_seen
FROM #case_orders AS o
LEFT JOIN #case_payments AS p ON p.order_id = o.order_id AND p.event_type = 'Capture'
UNION ALL
SELECT 'Filter in WHERE', COUNT(DISTINCT o.order_id)
FROM #case_orders AS o
LEFT JOIN #case_payments AS p ON p.order_id = o.order_id
WHERE p.event_type = 'Capture'
ORDER BY filter_position;
GO

-- 04. Explain why SUM DISTINCT drops sales
-- The 5000-cent capture on order 108 and the 5000-cent capture total on order 101 are separate orders. DISTINCT keeps only one of those amounts.
SELECT COUNT(*) AS orders_counted, SUM(captured_cents) AS correct_cents,
       SUM(DISTINCT captured_cents) AS distinct_amount_cents
FROM #case_facts WHERE order_id IN (101, 108);
GO

-- 05. Choose the denominator for a capture rate
-- Use the ratio of totals for the share of sales value captured. The average of order rates gives every order equal weight and answers a different question.
SELECT ROUND(100.0 * SUM(captured_cents) / NULLIF(SUM(sales_cents), 0), 2) AS value_coverage_pct,
       ROUND(AVG(100.0 * captured_cents / NULLIF(sales_cents, 0)), 2) AS average_order_pct
FROM #case_facts WHERE order_id IN (106, 108);
GO

-- 06. Separate zero activity from an undefined rate
-- There are no fulfilled orders on the selected date. COUNT returns zero, SUM returns NULL, and no sales exist to define a coverage rate.
SELECT COUNT(*) AS fulfilled_orders, SUM(sales_cents) AS raw_sales_cents,
       COALESCE(SUM(sales_cents), 0) AS display_sales_cents,
       ROUND(100.0 * SUM(captured_cents) / NULLIF(SUM(sales_cents), 0), 2) AS capture_pct
FROM #case_facts WHERE status = 'Fulfilled' AND order_day = '2026-12-05';
GO

-- 07. Explain a NULL trap in customer exclusion
-- A guest NULL in a NOT IN list makes nonmatching comparisons unknown. A correlated NOT EXISTS finds known customers with no Store orders.
SELECT 'NOT EXISTS' AS method, COUNT(DISTINCT o.customer_id) AS customer_count
FROM #case_orders AS o WHERE o.customer_id IS NOT NULL AND NOT EXISTS (
    SELECT 1 FROM #case_orders AS s WHERE s.channel = 'Store' AND s.customer_id = o.customer_id
)
UNION ALL
SELECT 'NOT IN', COUNT(DISTINCT o.customer_id)
FROM #case_orders AS o WHERE o.customer_id NOT IN (
    SELECT customer_id FROM #case_orders WHERE channel = 'Store'
)
ORDER BY method;
GO

-- 08. Explain why daily unique customers cannot be added
-- Someone can order on several days. Count once at the period level for unique reach and once per day for daily activity.
WITH daily AS (
    SELECT order_day, COUNT(DISTINCT customer_id) AS customers
    FROM #case_facts WHERE status = 'Fulfilled'
    GROUP BY order_day
)
SELECT (SELECT SUM(customers) FROM daily) AS customer_days,
       COUNT(DISTINCT customer_id) AS unique_customers
FROM #case_facts WHERE status = 'Fulfilled';
