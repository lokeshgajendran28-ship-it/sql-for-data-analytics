-- E01 - Scalar threshold
SELECT order_id, order_net
FROM #d5_order_facts
WHERE status = 'Completed' AND order_net > (
    SELECT AVG(order_net) FROM #d5_order_facts WHERE status = 'Completed'
)
ORDER BY order_id;
GO

-- E02 - Scalar value in SELECT
SELECT order_id, order_net,
       (SELECT ROUND(AVG(order_net), 2) FROM #d5_order_facts WHERE status = 'Completed') AS avg_order_net
FROM #d5_order_facts
WHERE status = 'Completed'
ORDER BY order_id;
GO

-- E03 - Multiple rows with IN
SELECT customer_id, customer_name
FROM #d5_customers
WHERE customer_id IN (SELECT customer_id FROM #d5_orders WHERE status = 'Completed')
ORDER BY customer_id;
GO

-- E04 - Correlated regional average
SELECT o.order_id, o.region, o.order_net
FROM #d5_order_facts AS o
WHERE o.status = 'Completed' AND o.order_net > (
    SELECT AVG(peer.order_net)
    FROM #d5_order_facts AS peer
    WHERE peer.status = 'Completed'
      AND (peer.region = o.region OR (peer.region IS NULL AND o.region IS NULL))
)
ORDER BY o.order_id;
GO

-- E05 - Nested membership
SELECT product_id, product_name
FROM #d5_products
WHERE product_id IN (
    SELECT product_id FROM #d5_sales WHERE order_id IN (
        SELECT order_id FROM #d5_orders WHERE region = 'East' AND status = 'Completed'
    )
)
ORDER BY product_id;
GO

-- E06 - EXISTS for completed orders
SELECT c.customer_id, c.customer_name
FROM #d5_customers AS c
WHERE EXISTS (
    SELECT 1 FROM #d5_orders AS o WHERE o.customer_id = c.customer_id AND o.status = 'Completed'
)
ORDER BY c.customer_id;
GO

-- E07 - Customers without orders
SELECT c.customer_id, c.customer_name
FROM #d5_customers AS c
WHERE NOT EXISTS (SELECT 1 FROM #d5_orders AS o WHERE o.customer_id = c.customer_id)
ORDER BY c.customer_id;
GO

-- E08 - NULL-safe NOT IN
SELECT customer_id, customer_name
FROM #d5_customers
WHERE customer_id NOT IN (SELECT customer_id FROM #d5_orders WHERE customer_id IS NOT NULL)
ORDER BY customer_id;
GO

-- E09 - One CTE for completed orders
WITH completed AS (
    SELECT region FROM #d5_orders WHERE status = 'Completed'
)
SELECT COALESCE(region, 'Unknown') AS region_label, COUNT(*) AS completed_count
FROM completed
GROUP BY COALESCE(region, 'Unknown')
ORDER BY region_label;
GO

-- E10 - Products above category average
WITH product_revenue AS (
    SELECT p.product_id, p.product_name, p.category,
           SUM(CASE WHEN o.status = 'Completed' THEN s.net ELSE 0 END) AS revenue
    FROM #d5_products AS p
    LEFT JOIN #d5_sales AS s ON s.product_id = p.product_id
    LEFT JOIN #d5_orders AS o ON o.order_id = s.order_id
    GROUP BY p.product_id, p.product_name, p.category
), category_average AS (
    SELECT category, AVG(revenue) AS avg_revenue
    FROM product_revenue
    GROUP BY category
)
SELECT p.category, p.product_name, p.revenue, ROUND(a.avg_revenue, 2) AS avg_revenue
FROM product_revenue AS p
JOIN category_average AS a ON a.category = p.category
WHERE p.revenue > a.avg_revenue
ORDER BY p.category, p.product_id;
GO

-- E11 - Recursive employee hierarchy
WITH org AS (
    SELECT employee_id, employee_name, manager_id, 0 AS depth
    FROM #d5_employees
    WHERE manager_id IS NULL
    UNION ALL
    SELECT e.employee_id, e.employee_name, e.manager_id, org.depth + 1
    FROM #d5_employees AS e
    JOIN org ON org.employee_id = e.manager_id
    WHERE org.depth < 10
)
SELECT employee_id, employee_name, manager_id, depth
FROM org
ORDER BY depth, employee_id;
GO

-- E12 - Derived table versus CTE
SELECT COALESCE(region, 'Unknown') AS region_label, COUNT(*) AS completed_count
FROM (SELECT region FROM #d5_orders WHERE status = 'Completed') AS completed
GROUP BY COALESCE(region, 'Unknown')
ORDER BY region_label;
GO

-- E13 - Customers spending above average
WITH customer_spend AS (
    SELECT c.customer_id, c.customer_name, c.home_region,
           COALESCE(SUM(o.order_net), 0) AS spend
    FROM #d5_customers AS c
    LEFT JOIN #d5_order_facts AS o ON o.customer_id = c.customer_id AND o.status = 'Completed'
    GROUP BY c.customer_id, c.customer_name, c.home_region
)
SELECT customer_id, customer_name, spend,
       (SELECT ROUND(AVG(spend), 2) FROM customer_spend) AS avg_spend
FROM customer_spend
WHERE spend > (SELECT AVG(spend) FROM customer_spend)
ORDER BY spend DESC, customer_id;
GO

-- E14 - Monthly revenue analysis
WITH monthly AS (
    SELECT m.month_start, COALESCE(SUM(o.order_net), 0) AS revenue
    FROM #d5_months AS m
    LEFT JOIN #d5_order_facts AS o ON o.month_start = m.month_start AND o.status = 'Completed'
    GROUP BY m.month_start
), comparison AS (
    SELECT month_start, revenue, LAG(revenue) OVER (ORDER BY month_start) AS prior_revenue
    FROM monthly
)
SELECT month_start, revenue, prior_revenue,
       ROUND(100.0 * (revenue - prior_revenue) / NULLIF(prior_revenue, 0), 2) AS growth_pct
FROM comparison
ORDER BY month_start;
GO

-- E15 - Customer segmentation
WITH customer_spend AS (
    SELECT c.customer_id, c.customer_name, c.home_region,
           COALESCE(SUM(o.order_net), 0) AS spend
    FROM #d5_customers AS c
    LEFT JOIN #d5_order_facts AS o ON o.customer_id = c.customer_id AND o.status = 'Completed'
    GROUP BY c.customer_id, c.customer_name, c.home_region
)
SELECT customer_id, customer_name, spend,
       CASE WHEN spend >= 200 THEN 'High'
            WHEN spend > 0 THEN 'Active'
            ELSE 'No completed spend' END AS segment
FROM customer_spend
ORDER BY spend DESC, customer_id;
GO
