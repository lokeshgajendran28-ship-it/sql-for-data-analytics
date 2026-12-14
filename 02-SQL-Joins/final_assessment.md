# Independent assessment · SQL Joins

**Status** · Awaiting independent submission and review

I’ll use the same fixture and write my own queries without opening the Day 2 solutions, examples or output log. For each task, I’ll submit the SQL, the output returned by SQL Server Express, and a short explanation of what one result row represents.

1. For each city, show the number of registered customers and the number who placed at least one December order. Include all registered cities.
2. List each department and the number of its employees who handled a cancelled order in November. Count each employee once and retain departments with zero.
3. List product pairs that appeared together on the same completed order. Show each pair once with the number of completed orders containing it. Explain how your query handles repeated lines for a product.
4. Find pending orders with no completed order for the same customer in November. Explain how you distinguish a missing match from a nullable field on a matched row.
5. For each manager, count completed orders handled by their direct reports across the fixture. Include managers whose direct reports handled zero completed orders.
6. Explain why joining orders to lines can inflate an order count. Demonstrate the issue with a query and show a corrected result for every order status.

I’ll score each task out of four. One point each goes to the join and filters, the correct grain, the required handling of duplicates or missing matches, and the explanation with reproducible output. I’ll record the score and any corrections after review.
