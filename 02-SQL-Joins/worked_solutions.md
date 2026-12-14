# Worked solutions

I use these notes to check why each query works. The [SQL file](solutions.sql) contains every complete statement, and the [output log](verified_outputs.md) records the SQL Server Express results. The expected rows for all exercises are in [expected_results.txt](expected_results.txt).

### B01 · List all customers and their order IDs, including customers with no orders.

Keep Customers on the left.

### B02 · Show orders 101 through 103 with their assigned employees.

Join Orders to Employees on EmployeeID.

### B03 · Use a right join to show every employee and their department.

Place Employees on the preserved right side.

### B04 · Create every pairing of Galway customers and Accessories products.

Use a cross join, then restrict each side to the target group.

### B05 · List employees who have managers and show each manager's name.

Use an inner self join because a manager match is required.

### B06 · Find customers who have never placed an order.

Test the order primary key after a left join.

### B07 · Show the product, quantity and charged unit price for order 102.

Read the historical price from the line and the display name from Products.

### M01 · Count completed orders for every customer, including zero counts.

Filter completed matches in ON and count the order key.

### M02 · Show only unmatched departments and employees in a single result.

Preserve both sides and test the primary keys for NULL.

### M03 · Show line count and line value for every order, including empty orders.

Count the line key and turn a missing sum into zero.

### M04 · Show each product sold on completed orders and its total units sold.

Join to completed order headers before aggregating line quantities.

### M05 · Find orders with more than one line.

Group the joined records by order and use HAVING on the count.

### M06 · Show pairs of different customers living in the same city, once per pair.

Use an inequality between IDs to exclude self-pairs and reversed duplicates.

### M07 · Show November pending orders with their customer and line count.

Keep the details join optional so the empty pending order remains visible.

### A01 · For Finance, report November completed order count and revenue per buying customer.

Count distinct orders and sum their charged line values.

### A02 · For Merchandising, show every product with zero completed November units.

Filter qualifying sales before joining back to the full product catalogue.

### A03 · For Operations, count completed orders handled by each department, including zero counts.

Start with Departments and apply the completed filter in the order join.

### A04 · For Finance, calculate November average completed order value by customer city.

Build one value per order first, then average the order values by city.

### A05 · For Sales Operations, find completed orders without an assigned employee.

Check the employee key after preserving all completed order headers.

### A06 · For pricing review, measure November completed revenue and the gap to current list prices by category.

Multiply both prices by quantity. Treat the gap as a current-list comparison because the fixture has no historical list-price data.
