-- P01 - Which completed orders are below the completed-order average? Return order ID and net.
SELECT order_id, order_net
FROM #d5_order_facts
WHERE status = 'Completed' AND order_net < (
    SELECT AVG(order_net) FROM #d5_order_facts WHERE status = 'Completed'
)
ORDER BY order_id;
GO

-- P02 - Find the highest-value completed order or orders, keeping ties.
SELECT order_id, order_net FROM #d5_order_facts
WHERE status = 'Completed' AND order_net = (
    SELECT MAX(order_net) FROM #d5_order_facts WHERE status = 'Completed'
)
ORDER BY order_id;
GO

-- P03 - Show each product with its units across completed orders. Include products with no sales.
SELECT p.product_id, p.product_name, COALESCE((
    SELECT SUM(s.qty) FROM #d5_sales AS s
    JOIN #d5_orders AS o ON o.order_id = s.order_id
    WHERE s.product_id = p.product_id AND o.status = 'Completed'
), 0) AS units
FROM #d5_products AS p ORDER BY p.product_id;
GO

-- P04 - List registered customers who placed a pending order. Use IN.
SELECT customer_id, customer_name
FROM #d5_customers
WHERE customer_id IN (SELECT customer_id FROM #d5_orders WHERE status = 'Pending')
ORDER BY customer_id;
GO

-- P05 - List registered customers who placed a cancelled order. Use EXISTS.
SELECT c.customer_id, c.customer_name
FROM #d5_customers AS c
WHERE EXISTS (
    SELECT 1 FROM #d5_orders AS o WHERE o.customer_id = c.customer_id AND o.status = 'Cancelled'
)
ORDER BY c.customer_id;
GO

-- P06 - Find all customers without a completed order, including customers with pending orders.
SELECT c.customer_id, c.customer_name
FROM #d5_customers AS c
WHERE NOT EXISTS (SELECT 1 FROM #d5_orders AS o WHERE o.customer_id = c.customer_id AND o.status = 'Completed')
ORDER BY c.customer_id;
GO

-- P07 - Find pending orders that have no line details.
SELECT o.order_id FROM #d5_orders AS o
WHERE o.status = 'Pending'
  AND NOT EXISTS (SELECT 1 FROM #d5_sales AS s WHERE s.order_id = o.order_id)
ORDER BY o.order_id;
GO

-- P08 - List products that never appear on a cancelled order. Use nested membership with NOT IN.
SELECT product_id, product_name
FROM #d5_products
WHERE product_id NOT IN (
    SELECT product_id FROM #d5_sales WHERE order_id IN (
        SELECT order_id FROM #d5_orders WHERE status = 'Cancelled'
    )
)
ORDER BY product_id;
GO

-- P09 - Find the customer's most recent order for each registered customer with orders. Keep date ties.
SELECT o.customer_id, o.order_id, o.order_date
FROM #d5_orders AS o
WHERE o.customer_id IS NOT NULL AND o.order_date = (
    SELECT MAX(peer.order_date) FROM #d5_orders AS peer WHERE peer.customer_id = o.customer_id
)
ORDER BY o.customer_id, o.order_id;
GO

-- P10 - Return orders with a line worth more than €75. Use EXISTS so each order appears once.
SELECT o.order_id, o.status FROM #d5_orders AS o
WHERE EXISTS (SELECT 1 FROM #d5_sales AS s WHERE s.order_id = o.order_id AND s.net > 75)
ORDER BY o.order_id;
GO

-- P11 - Return the completed order count for each registered customer, including zero.
SELECT c.customer_id, c.customer_name, (
    SELECT COUNT(*) FROM #d5_orders AS o WHERE o.customer_id = c.customer_id AND o.status = 'Completed'
) AS completed_count
FROM #d5_customers AS c ORDER BY c.customer_id;
GO

-- P12 - Find completed orders worth less than the average in their own region, matching NULL regions.
SELECT o.order_id, o.region, o.order_net
FROM #d5_order_facts AS o
WHERE o.status = 'Completed' AND o.order_net < (
    SELECT AVG(peer.order_net)
    FROM #d5_order_facts AS peer
    WHERE peer.status = 'Completed'
      AND (peer.region = o.region OR (peer.region IS NULL AND o.region IS NULL))
)
ORDER BY o.order_id;
GO

-- P13 - Show all sales lines whose order exceeds €100 in net value. Include line ID, order ID and net.
SELECT line_id, order_id, net FROM #d5_sales
WHERE order_id IN (SELECT order_id FROM #d5_order_facts WHERE order_net > 100)
ORDER BY line_id;
GO

-- P14 - Return the registered customers whose completed spend is below the customer average.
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
WHERE spend < (SELECT AVG(spend) FROM customer_spend)
ORDER BY spend DESC, customer_id;
GO

-- P15 - List all products at or below their category average revenue.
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
WHERE p.revenue <= a.avg_revenue
ORDER BY p.category, p.product_id;
GO

-- P16 - Use a CTE to list completed orders with at least two lines.
WITH line_counts AS (
    SELECT order_id, COUNT(*) AS line_count FROM #d5_sales GROUP BY order_id
)
SELECT o.order_id, l.line_count
FROM #d5_orders AS o JOIN line_counts AS l ON l.order_id = o.order_id
WHERE o.status = 'Completed' AND l.line_count >= 2
ORDER BY o.order_id;
GO

-- P17 - Count pending orders by region using a derived table.
SELECT COALESCE(region, 'Unknown') AS region_label, COUNT(*) AS pending_count
FROM (SELECT region FROM #d5_orders WHERE status = 'Pending') AS pending
GROUP BY COALESCE(region, 'Unknown')
ORDER BY region_label;
GO

-- P18 - Return the busiest completed-order month or months. Count orders before finding the maximum.
WITH month_counts AS (
    SELECT month_start, COUNT(*) AS completed_count
    FROM #d5_order_facts WHERE status = 'Completed' GROUP BY month_start
)
SELECT month_start, completed_count FROM month_counts
WHERE completed_count = (SELECT MAX(completed_count) FROM month_counts)
ORDER BY month_start;
GO

-- P19 - List calendar months with zero completed revenue.
WITH monthly AS (
    SELECT m.month_start, COALESCE(SUM(o.order_net), 0) AS revenue
    FROM #d5_months AS m
    LEFT JOIN #d5_order_facts AS o ON o.month_start = m.month_start AND o.status = 'Completed'
    GROUP BY m.month_start
), comparison AS (
    SELECT month_start, revenue, LAG(revenue) OVER (ORDER BY month_start) AS prior_revenue
    FROM monthly
)
SELECT month_start, revenue FROM comparison WHERE revenue = 0 ORDER BY month_start;
GO

-- P20 - Calculate the euro change from the previous month for every calendar month.
WITH monthly AS (
    SELECT m.month_start, COALESCE(SUM(o.order_net), 0) AS revenue
    FROM #d5_months AS m
    LEFT JOIN #d5_order_facts AS o ON o.month_start = m.month_start AND o.status = 'Completed'
    GROUP BY m.month_start
), comparison AS (
    SELECT month_start, revenue, LAG(revenue) OVER (ORDER BY month_start) AS prior_revenue
    FROM monthly
)
SELECT month_start, revenue, revenue - prior_revenue AS revenue_change
FROM comparison ORDER BY month_start;
GO

-- P21 - Summarize registered customers and revenue by home region.
WITH customer_spend AS (
    SELECT c.customer_id, c.customer_name, c.home_region,
           COALESCE(SUM(o.order_net), 0) AS spend
    FROM #d5_customers AS c
    LEFT JOIN #d5_order_facts AS o ON o.customer_id = c.customer_id AND o.status = 'Completed'
    GROUP BY c.customer_id, c.customer_name, c.home_region
)
SELECT home_region, COUNT(*) AS customer_count, SUM(spend) AS registered_revenue
FROM customer_spend GROUP BY home_region ORDER BY home_region;
GO

-- P22 - List registered customers with at least €200 in completed spend.
WITH customer_spend AS (
    SELECT c.customer_id, c.customer_name, c.home_region,
           COALESCE(SUM(o.order_net), 0) AS spend
    FROM #d5_customers AS c
    LEFT JOIN #d5_order_facts AS o ON o.customer_id = c.customer_id AND o.status = 'Completed'
    GROUP BY c.customer_id, c.customer_name, c.home_region
)
SELECT customer_id, customer_name, spend FROM customer_spend
WHERE spend >= 200 ORDER BY spend DESC, customer_id;
GO

-- P23 - Calculate completed average order value by order region using a CTE.
WITH regional AS (
    SELECT COALESCE(region, 'Unknown') AS region_label, SUM(order_net) AS revenue,
           COUNT(order_net) AS priced_orders
    FROM #d5_order_facts WHERE status = 'Completed'
    GROUP BY COALESCE(region, 'Unknown')
)
SELECT region_label, ROUND(revenue / NULLIF(priced_orders, 0), 2) AS avg_order_value
FROM regional ORDER BY region_label;
GO

-- P24 - Find regions with completed revenue above the average regional total, including the unknown region.
WITH regional AS (
    SELECT COALESCE(region, 'Unknown') AS region_label, SUM(order_net) AS revenue
    FROM #d5_order_facts WHERE status = 'Completed' GROUP BY COALESCE(region, 'Unknown')
)
SELECT region_label, revenue FROM regional
WHERE revenue > (SELECT AVG(revenue) FROM regional)
ORDER BY revenue DESC, region_label;
GO

-- P25 - Show monthly revenue from guest checkouts. Include months without guest revenue.
WITH guest_revenue AS (
    SELECT month_start, SUM(order_net) AS revenue
    FROM #d5_order_facts WHERE status = 'Completed' AND customer_id IS NULL
    GROUP BY month_start
)
SELECT m.month_start, COALESCE(g.revenue, 0) AS guest_revenue
FROM #d5_months AS m LEFT JOIN guest_revenue AS g ON g.month_start = m.month_start
ORDER BY m.month_start;
GO

-- P26 - Return all employees at depth two using a recursive CTE.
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
SELECT employee_id, employee_name FROM org WHERE depth = 2 ORDER BY employee_id;
GO

-- P27 - Summarize employee counts by depth using a recursive CTE.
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
SELECT depth, COUNT(*) AS employees_at_depth FROM org GROUP BY depth ORDER BY depth;
GO

-- P28 - List descendants of employee 2 with relative depth. Exclude employee 2 from the result.
WITH org AS (
    SELECT employee_id, employee_name, manager_id, 0 AS depth
    FROM #d5_employees
    WHERE employee_id = 2
    UNION ALL
    SELECT e.employee_id, e.employee_name, e.manager_id, org.depth + 1
    FROM #d5_employees AS e
    JOIN org ON org.employee_id = e.manager_id
    WHERE org.depth < 10
)
SELECT employee_id, employee_name, depth FROM org WHERE depth > 0 ORDER BY depth, employee_id;
GO

-- P29 - Find catalogue products representing at least half the completed revenue in their category.
WITH product_revenue AS (
    SELECT p.product_id, p.product_name, p.category,
           SUM(CASE WHEN o.status = 'Completed' THEN s.net ELSE 0 END) AS revenue
    FROM #d5_products AS p
    LEFT JOIN #d5_sales AS s ON s.product_id = p.product_id
    LEFT JOIN #d5_orders AS o ON o.order_id = s.order_id
    GROUP BY p.product_id, p.product_name, p.category
), category_totals AS (
    SELECT category, SUM(revenue) AS category_revenue
    FROM product_revenue GROUP BY category
)
SELECT p.category, p.product_name, p.revenue, t.category_revenue
FROM product_revenue AS p JOIN category_totals AS t ON t.category = p.category
WHERE t.category_revenue > 0 AND 2 * p.revenue >= t.category_revenue
ORDER BY p.category, p.product_id;
GO

-- P30 - Reconcile completed revenue between the order and deduplicated line grains. Return both totals and the difference.
WITH totals AS (
    SELECT (SELECT SUM(order_net) FROM #d5_order_facts WHERE status = 'Completed') AS order_total,
           (SELECT SUM(s.net) FROM #d5_sales AS s
            JOIN #d5_orders AS o ON o.order_id = s.order_id WHERE o.status = 'Completed') AS line_total
)
SELECT order_total, line_total, order_total - line_total AS difference FROM totals;
GO
