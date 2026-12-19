# Day 5 · Subqueries and Common Table Expressions

19 December 2026

A subquery answers a smaller question inside a larger query. Start with the inner question and identify the shape of its result. For example, an average order value is one number, while a list of customers who placed orders is a set of IDs.

- A **scalar subquery** returns one column and at most one row. An empty result becomes NULL. SQL Server raises an error if it returns multiple rows. An aggregate such as `AVG` without `GROUP BY` returns one row, even when the average itself is NULL.
- A **multiple-row subquery** can supply a list to `IN`. A **nested subquery** places one subquery inside another, such as selecting products from lines whose order IDs meet a separate condition.
- A **correlated subquery** refers to a value from the outer query. Read it as asking a question about the current outer row. SQL Server can choose a plan that evaluates it differently.
- **IN and EXISTS** can express the same positive membership test. `IN` compares a value with a result set. `EXISTS` asks whether a matching row exists. `NOT EXISTS` is useful for absence checks. With `NOT IN`, a NULL in the list can make unmatched comparisons unknown, so filter NULLs explicitly.
- A **CTE** introduces a named query for the next statement. SQL Server uses `WITH` and expects a preceding statement in the same batch to end with a semicolon. Define **multiple CTEs** with commas and let later CTEs refer to earlier ones.
- A **recursive CTE** starts from an anchor and repeatedly follows the recursive member. Example 11 stops when there are no child rows or depth reaches ten. The seed hierarchy is acyclic. The depth limit keeps the sample bounded even if the relationships change. SQL Server also offers an outer `OPTION (MAXRECURSION n)` safeguard. SQLite uses `WITH RECURSIVE` for the lab example.
- A **CTE versus an inline subquery** is often a readability choice. Examples 09 and 12 produce the same result. A CTE is scoped to one statement and does not guarantee storage or a faster plan.

## Worked examples

Run the setup described in the [module README](README.md). The [captured SQL Server output](verified_outputs.md) follows the same example numbers.

### E01 · Scalar threshold

The inner average produces one value. Compare each completed order against it.

```sql
SELECT order_id, order_net
FROM #d5_order_facts
WHERE status = 'Completed' AND order_net > (
    SELECT AVG(order_net) FROM #d5_order_facts WHERE status = 'Completed'
)
ORDER BY order_id;
```

### E02 · Scalar value in SELECT

Show the same overall average alongside every completed order.

```sql
SELECT order_id, order_net,
       (SELECT ROUND(AVG(order_net), 2) FROM #d5_order_facts WHERE status = 'Completed') AS avg_order_net
FROM #d5_order_facts
WHERE status = 'Completed'
ORDER BY order_id;
```

### E03 · Multiple rows with IN

Check membership in a list of IDs from completed orders. Repeated IDs do not duplicate customers.

```sql
SELECT customer_id, customer_name
FROM #d5_customers
WHERE customer_id IN (SELECT customer_id FROM #d5_orders WHERE status = 'Completed')
ORDER BY customer_id;
```

### E04 · Correlated regional average

Match the inner region to the current order's region, including the unknown region.

```sql
SELECT o.order_id, o.region, o.order_net
FROM #d5_order_facts AS o
WHERE o.status = 'Completed' AND o.order_net > (
    SELECT AVG(peer.order_net)
    FROM #d5_order_facts AS peer
    WHERE peer.status = 'Completed'
      AND (peer.region = o.region OR (peer.region IS NULL AND o.region IS NULL))
)
ORDER BY o.order_id;
```

### E05 · Nested membership

Find products that appear on lines belonging to East completed orders.

```sql
SELECT product_id, product_name
FROM #d5_products
WHERE product_id IN (
    SELECT product_id FROM #d5_sales WHERE order_id IN (
        SELECT order_id FROM #d5_orders WHERE region = 'East' AND status = 'Completed'
    )
)
ORDER BY product_id;
```

### E06 · EXISTS for completed orders

Match the same customer set as example 03 by checking for a related row.

```sql
SELECT c.customer_id, c.customer_name
FROM #d5_customers AS c
WHERE EXISTS (
    SELECT 1 FROM #d5_orders AS o WHERE o.customer_id = c.customer_id AND o.status = 'Completed'
)
ORDER BY c.customer_id;
```

### E07 · Customers without orders

Start from the customer roster and check for the absence of an order of any status.

```sql
SELECT c.customer_id, c.customer_name
FROM #d5_customers AS c
WHERE NOT EXISTS (SELECT 1 FROM #d5_orders AS o WHERE o.customer_id = c.customer_id)
ORDER BY c.customer_id;
```

### E08 · NULL-safe NOT IN

Remove the guest NULL from the membership list before negating it.

```sql
SELECT customer_id, customer_name
FROM #d5_customers
WHERE customer_id NOT IN (SELECT customer_id FROM #d5_orders WHERE customer_id IS NOT NULL)
ORDER BY customer_id;
```

### E09 · One CTE for completed orders

Name the filtered rows and use them to count orders for each region.

```sql
WITH completed AS (
    SELECT region FROM #d5_orders WHERE status = 'Completed'
)
SELECT COALESCE(region, 'Unknown') AS region_label, COUNT(*) AS completed_count
FROM completed
GROUP BY COALESCE(region, 'Unknown')
ORDER BY region_label;
```

### E10 · Products above category average

Sum completed line revenue by product before averaging across the full category catalogue.

```sql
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
```

### E11 · Recursive employee hierarchy

Start at the root and follow each manager relationship, adding one to the depth at each level.

```sql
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
```

### E12 · Derived table versus CTE

The derived table keeps the regional count inside FROM. Compare its result with example 09.

```sql
SELECT COALESCE(region, 'Unknown') AS region_label, COUNT(*) AS completed_count
FROM (SELECT region FROM #d5_orders WHERE status = 'Completed') AS completed
GROUP BY COALESCE(region, 'Unknown')
ORDER BY region_label;
```

### E13 · Customers spending above average

Compare completed spend per registered customer against the mean across all registered customers, including zero spend.

```sql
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
```

### E14 · Monthly revenue analysis

Keep inactive months and calculate growth only when the previous month has nonzero revenue.

```sql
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
```

### E15 · Customer segmentation

Segment registered customers using completed spend with explicit boundaries.

```sql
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
```
