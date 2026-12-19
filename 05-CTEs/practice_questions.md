# Day 5 practice

Use the Day 5 [setup](README.md#run-in-sql-server-express). Attempt each task before opening the [separate SQL solutions](solutions.sql). Keep ties where asked and use completed orders for revenue unless the question specifies another status.

1. Which completed orders are below the completed-order average? Return order ID and net.
2. Find the highest-value completed order or orders, keeping ties.
3. Show each product with its units across completed orders. Include products with no sales.
4. List registered customers who placed a pending order. Use IN.
5. List registered customers who placed a cancelled order. Use EXISTS.
6. Find all customers without a completed order, including customers with pending orders.
7. Find pending orders that have no line details.
8. List products that never appear on a cancelled order. Use nested membership with NOT IN.
9. Find the customer's most recent order for each registered customer with orders. Keep date ties.
10. Return orders with a line worth more than €75. Use EXISTS so each order appears once.
11. Return the completed order count for each registered customer, including zero.
12. Find completed orders worth less than the average in their own region, matching NULL regions.
13. Show all sales lines whose order exceeds €100 in net value. Include line ID, order ID and net.
14. Return the registered customers whose completed spend is below the customer average.
15. List all products at or below their category average revenue.
16. Use a CTE to list completed orders with at least two lines.
17. Count pending orders by region using a derived table.
18. Return the busiest completed-order month or months. Count orders before finding the maximum.
19. List calendar months with zero completed revenue.
20. Calculate the euro change from the previous month for every calendar month.
21. Summarize registered customers and revenue by home region.
22. List registered customers with at least €200 in completed spend.
23. Calculate completed average order value by order region using a CTE.
24. Find regions with completed revenue above the average regional total, including the unknown region.
25. Show monthly revenue from guest checkouts. Include months without guest revenue.
26. Return all employees at depth two using a recursive CTE.
27. Summarize employee counts by depth using a recursive CTE.
28. List descendants of employee 2 with relative depth. Exclude employee 2 from the result.
29. Find catalogue products representing at least half the completed revenue in their category.
30. Reconcile completed revenue between the order and deduplicated line grains. Return both totals and the difference.
