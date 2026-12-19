-- V01 - Retail and hierarchy assertions
IF (SELECT COUNT(*) FROM #d5_orders WHERE status = 'Completed') <> 7
   OR (SELECT SUM(order_net) FROM #d5_order_facts WHERE status = 'Completed') <> 655
   OR (SELECT SUM(s.net) FROM #d5_sales AS s JOIN #d5_orders AS o ON o.order_id = s.order_id
       WHERE o.status = 'Completed') <> 655
   OR (SELECT COUNT(*) FROM #d5_sales) <> 16
    THROW 50001, 'Completed revenue or line reconciliation failed.', 1;

IF (SELECT COUNT(*) FROM #d5_customers AS c WHERE NOT EXISTS (
    SELECT 1 FROM #d5_orders AS o WHERE o.customer_id = c.customer_id
)) <> 2
   OR EXISTS (SELECT 1 FROM #d5_customers WHERE customer_id NOT IN (SELECT customer_id FROM #d5_orders))
    THROW 50002, 'Order absence or guest NULL test failed.', 1;

DECLARE @EmployeeCount int, @MaxDepth int;
WITH org AS (
    SELECT employee_id, 0 AS depth FROM #d5_employees WHERE manager_id IS NULL
    UNION ALL
    SELECT e.employee_id, org.depth + 1
    FROM #d5_employees AS e JOIN org ON e.manager_id = org.employee_id
    WHERE org.depth < 10
)
SELECT @EmployeeCount = COUNT(*), @MaxDepth = MAX(depth) FROM org;

IF @EmployeeCount <> 6 OR @MaxDepth <> 3
    THROW 50003, 'Hierarchy test failed.', 1;

SELECT 'PASS' AS reconciliation, 'PASS' AS guest_null_and_absence, 'PASS' AS recursion;
GO
