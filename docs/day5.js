export const day5Topics = [
  [
    "d5-example-01",
    "Day 5 · Scalar threshold",
    "The inner average produces one value. Compare each completed order against it.",
    "SELECT order_id, order_net\nFROM order_facts\nWHERE status = 'Completed' AND order_net > (\n    SELECT AVG(order_net) FROM order_facts WHERE status = 'Completed'\n)\nORDER BY order_id"
  ],
  [
    "d5-example-02",
    "Day 5 · Scalar value in SELECT",
    "Show the same overall average alongside every completed order.",
    "SELECT order_id, order_net,\n       (SELECT ROUND(AVG(order_net), 2) FROM order_facts WHERE status = 'Completed') AS avg_order_net\nFROM order_facts\nWHERE status = 'Completed'\nORDER BY order_id"
  ],
  [
    "d5-example-03",
    "Day 5 · Multiple rows with IN",
    "Check membership in a list of IDs from completed orders. Repeated IDs do not duplicate customers.",
    "SELECT customer_id, customer_name\nFROM customers\nWHERE customer_id IN (SELECT customer_id FROM orders WHERE status = 'Completed')\nORDER BY customer_id"
  ],
  [
    "d5-example-04",
    "Day 5 · Correlated regional average",
    "Match the inner region to the current order's region, including the unknown region.",
    "SELECT o.order_id, o.region, o.order_net\nFROM order_facts AS o\nWHERE o.status = 'Completed' AND o.order_net > (\n    SELECT AVG(peer.order_net)\n    FROM order_facts AS peer\n    WHERE peer.status = 'Completed'\n      AND (peer.region = o.region OR (peer.region IS NULL AND o.region IS NULL))\n)\nORDER BY o.order_id"
  ],
  [
    "d5-example-05",
    "Day 5 · Nested membership",
    "Find products that appear on lines belonging to East completed orders.",
    "SELECT product_id, product_name\nFROM products\nWHERE product_id IN (\n    SELECT product_id FROM sales WHERE order_id IN (\n        SELECT order_id FROM orders WHERE region = 'East' AND status = 'Completed'\n    )\n)\nORDER BY product_id"
  ],
  [
    "d5-example-06",
    "Day 5 · EXISTS for completed orders",
    "Match the same customer set as example 03 by checking for a related row.",
    "SELECT c.customer_id, c.customer_name\nFROM customers AS c\nWHERE EXISTS (\n    SELECT 1 FROM orders AS o WHERE o.customer_id = c.customer_id AND o.status = 'Completed'\n)\nORDER BY c.customer_id"
  ],
  [
    "d5-example-07",
    "Day 5 · Customers without orders",
    "Start from the customer roster and check for the absence of an order of any status.",
    "SELECT c.customer_id, c.customer_name\nFROM customers AS c\nWHERE NOT EXISTS (SELECT 1 FROM orders AS o WHERE o.customer_id = c.customer_id)\nORDER BY c.customer_id"
  ],
  [
    "d5-example-08",
    "Day 5 · NULL-safe NOT IN",
    "Remove the guest NULL from the membership list before negating it.",
    "SELECT customer_id, customer_name\nFROM customers\nWHERE customer_id NOT IN (SELECT customer_id FROM orders WHERE customer_id IS NOT NULL)\nORDER BY customer_id"
  ],
  [
    "d5-example-09",
    "Day 5 · One CTE for completed orders",
    "Name the filtered rows and use them to count orders for each region.",
    "WITH completed AS (\n    SELECT region FROM orders WHERE status = 'Completed'\n)\nSELECT COALESCE(region, 'Unknown') AS region_label, COUNT(*) AS completed_count\nFROM completed\nGROUP BY COALESCE(region, 'Unknown')\nORDER BY region_label"
  ],
  [
    "d5-example-10",
    "Day 5 · Products above category average",
    "Sum completed line revenue by product before averaging across the full category catalogue.",
    "WITH product_revenue AS (\n    SELECT p.product_id, p.product_name, p.category,\n           SUM(CASE WHEN o.status = 'Completed' THEN s.net ELSE 0 END) AS revenue\n    FROM products AS p\n    LEFT JOIN sales AS s ON s.product_id = p.product_id\n    LEFT JOIN orders AS o ON o.order_id = s.order_id\n    GROUP BY p.product_id, p.product_name, p.category\n), category_average AS (\n    SELECT category, AVG(revenue) AS avg_revenue\n    FROM product_revenue\n    GROUP BY category\n)\nSELECT p.category, p.product_name, p.revenue, ROUND(a.avg_revenue, 2) AS avg_revenue\nFROM product_revenue AS p\nJOIN category_average AS a ON a.category = p.category\nWHERE p.revenue > a.avg_revenue\nORDER BY p.category, p.product_id"
  ],
  [
    "d5-example-11",
    "Day 5 · Recursive employee hierarchy",
    "Start at the root and follow each manager relationship, adding one to the depth at each level.",
    "WITH RECURSIVE org AS (\n    SELECT employee_id, employee_name, manager_id, 0 AS depth\n    FROM employees\n    WHERE manager_id IS NULL\n    UNION ALL\n    SELECT e.employee_id, e.employee_name, e.manager_id, org.depth + 1\n    FROM employees AS e\n    JOIN org ON org.employee_id = e.manager_id\n    WHERE org.depth < 10\n)\nSELECT employee_id, employee_name, manager_id, depth\nFROM org\nORDER BY depth, employee_id"
  ],
  [
    "d5-example-12",
    "Day 5 · Derived table versus CTE",
    "The derived table keeps the regional count inside FROM. Compare its result with example 09.",
    "SELECT COALESCE(region, 'Unknown') AS region_label, COUNT(*) AS completed_count\nFROM (SELECT region FROM orders WHERE status = 'Completed') AS completed\nGROUP BY COALESCE(region, 'Unknown')\nORDER BY region_label"
  ],
  [
    "d5-example-13",
    "Day 5 · Customers spending above average",
    "Compare completed spend per registered customer against the mean across all registered customers, including zero spend.",
    "WITH customer_spend AS (\n    SELECT c.customer_id, c.customer_name, c.home_region,\n           COALESCE(SUM(o.order_net), 0) AS spend\n    FROM customers AS c\n    LEFT JOIN order_facts AS o ON o.customer_id = c.customer_id AND o.status = 'Completed'\n    GROUP BY c.customer_id, c.customer_name, c.home_region\n)\nSELECT customer_id, customer_name, spend,\n       (SELECT ROUND(AVG(spend), 2) FROM customer_spend) AS avg_spend\nFROM customer_spend\nWHERE spend > (SELECT AVG(spend) FROM customer_spend)\nORDER BY spend DESC, customer_id"
  ],
  [
    "d5-example-14",
    "Day 5 · Monthly revenue analysis",
    "Keep inactive months and calculate growth only when the previous month has nonzero revenue.",
    "WITH monthly AS (\n    SELECT m.month_start, COALESCE(SUM(o.order_net), 0) AS revenue\n    FROM months AS m\n    LEFT JOIN order_facts AS o ON o.month_start = m.month_start AND o.status = 'Completed'\n    GROUP BY m.month_start\n), comparison AS (\n    SELECT month_start, revenue, LAG(revenue) OVER (ORDER BY month_start) AS prior_revenue\n    FROM monthly\n)\nSELECT month_start, revenue, prior_revenue,\n       ROUND(100.0 * (revenue - prior_revenue) / NULLIF(prior_revenue, 0), 2) AS growth_pct\nFROM comparison\nORDER BY month_start"
  ],
  [
    "d5-example-15",
    "Day 5 · Customer segmentation",
    "Segment registered customers using completed spend with explicit boundaries.",
    "WITH customer_spend AS (\n    SELECT c.customer_id, c.customer_name, c.home_region,\n           COALESCE(SUM(o.order_net), 0) AS spend\n    FROM customers AS c\n    LEFT JOIN order_facts AS o ON o.customer_id = c.customer_id AND o.status = 'Completed'\n    GROUP BY c.customer_id, c.customer_name, c.home_region\n)\nSELECT customer_id, customer_name, spend,\n       CASE WHEN spend >= 200 THEN 'High'\n            WHEN spend > 0 THEN 'Active'\n            ELSE 'No completed spend' END AS segment\nFROM customer_spend\nORDER BY spend DESC, customer_id"
  ]
];

export const day5Challenges = [
  [
    "d5-practice-04",
    "Beginner",
    "Day 5 · Exercise 04",
    "List registered customers who placed a pending order. Use IN. Order by customer ID.",
    "-- Write your Day 5 query here.",
    "SELECT customer_id, customer_name\nFROM customers\nWHERE customer_id IN (SELECT customer_id FROM orders WHERE status = 'Pending')\nORDER BY customer_id"
  ],
  [
    "d5-practice-07",
    "Beginner",
    "Day 5 · Exercise 07",
    "Find pending orders that have no line details. Order by order ID.",
    "-- Write your Day 5 query here.",
    "SELECT o.order_id FROM orders AS o\nWHERE o.status = 'Pending'\n  AND NOT EXISTS (SELECT 1 FROM sales AS s WHERE s.order_id = o.order_id)\nORDER BY o.order_id"
  ],
  [
    "d5-practice-16",
    "Intermediate",
    "Day 5 · Exercise 16",
    "Use a CTE to list completed orders with at least two lines. Order by order ID.",
    "-- Write your Day 5 query here.",
    "WITH line_counts AS (\n    SELECT order_id, COUNT(*) AS line_count FROM sales GROUP BY order_id\n)\nSELECT o.order_id, l.line_count\nFROM orders AS o JOIN line_counts AS l ON l.order_id = o.order_id\nWHERE o.status = 'Completed' AND l.line_count >= 2\nORDER BY o.order_id"
  ],
  [
    "d5-practice-20",
    "Intermediate",
    "Day 5 · Exercise 20",
    "Calculate the euro change from the previous month for every calendar month. Return month start, revenue and revenue change, ordered by month.",
    "-- Write your Day 5 query here.",
    "WITH monthly AS (\n    SELECT m.month_start, COALESCE(SUM(o.order_net), 0) AS revenue\n    FROM months AS m\n    LEFT JOIN order_facts AS o ON o.month_start = m.month_start AND o.status = 'Completed'\n    GROUP BY m.month_start\n), comparison AS (\n    SELECT month_start, revenue, LAG(revenue) OVER (ORDER BY month_start) AS prior_revenue\n    FROM monthly\n)\nSELECT month_start, revenue, revenue - prior_revenue AS revenue_change\nFROM comparison ORDER BY month_start"
  ],
  [
    "d5-practice-22",
    "Intermediate",
    "Day 5 · Exercise 22",
    "List registered customers with at least €200 in completed spend. Return customer ID, name and spend. Order by spend descending, then ID.",
    "-- Write your Day 5 query here.",
    "WITH customer_spend AS (\n    SELECT c.customer_id, c.customer_name, c.home_region,\n           COALESCE(SUM(o.order_net), 0) AS spend\n    FROM customers AS c\n    LEFT JOIN order_facts AS o ON o.customer_id = c.customer_id AND o.status = 'Completed'\n    GROUP BY c.customer_id, c.customer_name, c.home_region\n)\nSELECT customer_id, customer_name, spend FROM customer_spend\nWHERE spend >= 200 ORDER BY spend DESC, customer_id"
  ],
  [
    "d5-practice-26",
    "Advanced",
    "Day 5 · Exercise 26",
    "Return all employees at depth two using a recursive CTE. Return employee ID and name, ordered by ID.",
    "-- Write your Day 5 query here.",
    "WITH RECURSIVE org AS (\n    SELECT employee_id, employee_name, manager_id, 0 AS depth\n    FROM employees\n    WHERE manager_id IS NULL\n    UNION ALL\n    SELECT e.employee_id, e.employee_name, e.manager_id, org.depth + 1\n    FROM employees AS e\n    JOIN org ON org.employee_id = e.manager_id\n    WHERE org.depth < 10\n)\nSELECT employee_id, employee_name FROM org WHERE depth = 2 ORDER BY employee_id"
  ]
];

export const day5Flashcards = [
  [
    "What is a subquery?",
    "It is a query inside another SQL statement. The outer query uses its result."
  ],
  [
    "What is a scalar subquery?",
    "It returns one column and at most one row, so SQL can use it as a single value."
  ],
  [
    "What happens when a scalar subquery returns no rows?",
    "It evaluates to NULL."
  ],
  [
    "What happens when a scalar subquery returns two rows in SQL Server?",
    "SQL Server raises an error. Make the query return a single row or use a set comparison."
  ],
  [
    "How do you use a subquery that returns many IDs?",
    "Use IN to check whether a value is in the list."
  ],
  [
    "What makes a subquery correlated?",
    "It refers to a value from the outer query, such as the current customer's ID."
  ],
  [
    "What is a nested subquery?",
    "It is a query inside another subquery. Each level answers part of the larger question."
  ],
  [
    "What does EXISTS check?",
    "It checks whether the inner query returns at least one row."
  ],
  [
    "Why do people write SELECT 1 inside EXISTS?",
    "It makes clear that only the presence of a row matters."
  ],
  [
    "What does NOT EXISTS check?",
    "It keeps an outer row when the inner query finds no match."
  ],
  [
    "When do you choose IN or EXISTS?",
    "I use IN to read a list of values and EXISTS to test for a related row. I check the plan if performance matters."
  ],
  [
    "Why is NOT IN risky with NULL values?",
    "If the list contains NULL, a value with no matching entry can compare as unknown and be filtered out."
  ],
  [
    "What is a CTE?",
    "It is a named query expression for the statement that follows WITH."
  ],
  [
    "How do you write multiple CTEs?",
    "Write WITH once, separate the definitions with commas and reference earlier definitions as needed."
  ],
  [
    "How long is a CTE available?",
    "It is available to the single statement immediately after the WITH clause."
  ],
  [
    "Does a CTE store its rows in a table?",
    "A CTE defines a query. Its execution plan determines how the engine evaluates it."
  ],
  [
    "What are the two parts of a recursive CTE?",
    "The anchor returns the starting rows. The recursive part uses previous rows to find the next ones."
  ],
  [
    "How do you control recursion depth?",
    "Use a rule that ends the walk, such as a depth check. SQL Server also supports MAXRECURSION on the outer statement."
  ],
  [
    "When would you use a CTE instead of a subquery?",
    "I choose a CTE when naming intermediate steps helps a report read clearly. I use an inline subquery for a short condition or calculation."
  ],
  [
    "Why total spend per customer before finding the average?",
    "It gives each customer one value, regardless of how many orders they placed."
  ]
];
