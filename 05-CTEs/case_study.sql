-- C01 - Customers spending above average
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

-- C02 - Products above category average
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

-- C03 - Customers without orders
SELECT c.customer_id, c.customer_name
FROM #d5_customers AS c
WHERE NOT EXISTS (SELECT 1 FROM #d5_orders AS o WHERE o.customer_id = c.customer_id)
ORDER BY c.customer_id;
GO

-- C04 - Monthly revenue analysis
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

-- C05 - Customer segmentation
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

-- C06 - Regional sales performance
WITH regional AS (
    SELECT COALESCE(region, 'Unknown') AS region_label, COUNT(*) AS order_count,
           SUM(order_net) AS revenue
    FROM #d5_order_facts
    WHERE status = 'Completed'
    GROUP BY COALESCE(region, 'Unknown')
)
SELECT region_label, order_count, revenue,
       ROUND(100.0 * revenue / NULLIF((SELECT SUM(revenue) FROM regional), 0), 2) AS revenue_share_pct
FROM regional
ORDER BY revenue DESC, region_label;
GO
