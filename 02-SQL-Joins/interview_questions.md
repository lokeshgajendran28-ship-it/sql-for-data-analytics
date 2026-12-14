# SQL Joins interview practice

I use these answers as speaking notes and explain the result grain before discussing totals.

### 1. What is a join?

It combines rows based on a relationship, like matching an order’s customer ID to the customer record.

### 2. When would you use an inner join?

I use it when the report only needs records with a match, such as order lines with their product names.

### 3. When would you use a left join?

I use it when every row on the left belongs in the report, including products with no sales.

### 4. What does a right join preserve?

It preserves every row on the right. I can swap the tables and express the same matching logic with a left join.

### 5. What does a full outer join return?

It gives me matching pairs and unmatched rows from both tables. An unmatched row has NULLs on the missing side.

### 6. What does a cross join do?

It gives me every possible pair. Three departments and six products produce eighteen combinations.

### 7. How do you get an employee’s manager?

I join Employees to itself. One alias represents the employee, and the other represents the manager referenced by ManagerID.

### 8. What is a primary key?

It uniquely identifies a row. A key can contain several columns, like order ID and line number.

### 9. What is a foreign key?

It makes a reference point to an existing parent row. An optional reference can store NULL if the column allows it.

### 10. How do you join four retail tables?

I follow the keys from customer to order to line to product. I check the output grain as I add each table.

### 11. How do ON and WHERE differ in a left join?

ON decides what counts as a match. WHERE filters the result, so a filter on the right table can remove the unmatched rows.

### 12. How do you find customers with no orders?

I left join customers to orders and check where the order ID is NULL. I use order ID because every real order has one.

### 13. What happens when both join keys are NULL?

With an equality join, they don’t match. I use IS NULL when I need to check for missing values.

### 14. Why can COUNT(*) return one for an empty department?

The left join still produces a department row. COUNT on the employee ID skips its NULL and gives zero.

### 15. Why is an order ID repeated after a join?

A single order can have several lines. Each matching line contributes a row, so I expect the ID to repeat.

### 16. How do you check a join that unexpectedly multiplies rows?

I check the keys for repeated values on both sides, verify that I used the full relationship and compare counts at the intended grain.

### 17. Would you use DISTINCT to fix extra rows?

I first check the join and decide what one row should represent. DISTINCT is useful when the report explicitly asks for unique values.

### 18. How do you calculate average order value with line-level data?

I total each order’s lines first, then average the order totals. That gives every order the same weight.

### 19. Which price would you use for recorded sales?

I use the unit price stored on the order line. The catalogue price might have changed since the sale.

### 20. How do you count only completed orders and keep all customers?

I put the completed status in the left join’s ON clause, then count the matched order IDs for each customer.

## Common interview mistakes

- Describing a left join without naming the table whose rows must be preserved.
- Saying that a join returns one row per key without checking cardinality.
- Using `= NULL` or testing a nullable business field when identifying missing matches.
- Using `COUNT(*)` to count children after an outer join.
- Adding a `WHERE` filter on the optional table and losing the zero-activity rows.
- Grouping by name alone or averaging line values when the question asks about orders.
