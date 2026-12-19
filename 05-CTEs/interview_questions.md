# Day 5 interview questions

### 1. What is a subquery?

It is a query inside another SQL statement. The outer query uses its result.

### 2. What is a scalar subquery?

It returns one column and at most one row, so SQL can use it as a single value.

### 3. What happens when a scalar subquery returns no rows?

It evaluates to NULL.

### 4. What happens when a scalar subquery returns two rows in SQL Server?

SQL Server raises an error. Make the query return a single row or use a set comparison.

### 5. How do you use a subquery that returns many IDs?

Use IN to check whether a value is in the list.

### 6. What makes a subquery correlated?

It refers to a value from the outer query, such as the current customer's ID.

### 7. What is a nested subquery?

It is a query inside another subquery. Each level answers part of the larger question.

### 8. What does EXISTS check?

It checks whether the inner query returns at least one row.

### 9. Why do people write SELECT 1 inside EXISTS?

It makes clear that only the presence of a row matters.

### 10. What does NOT EXISTS check?

It keeps an outer row when the inner query finds no match.

### 11. When do you choose IN or EXISTS?

I use IN to read a list of values and EXISTS to test for a related row. I check the plan if performance matters.

### 12. Why is NOT IN risky with NULL values?

If the list contains NULL, a value with no matching entry can compare as unknown and be filtered out.

### 13. What is a CTE?

It is a named query expression for the statement that follows WITH.

### 14. How do you write multiple CTEs?

Write WITH once, separate the definitions with commas and reference earlier definitions as needed.

### 15. How long is a CTE available?

It is available to the single statement immediately after the WITH clause.

### 16. Does a CTE store its rows in a table?

A CTE defines a query. Its execution plan determines how the engine evaluates it.

### 17. What are the two parts of a recursive CTE?

The anchor returns the starting rows. The recursive part uses previous rows to find the next ones.

### 18. How do you control recursion depth?

Use a rule that ends the walk, such as a depth check. SQL Server also supports MAXRECURSION on the outer statement.

### 19. When would you use a CTE instead of a subquery?

I choose a CTE when naming intermediate steps helps a report read clearly. I use an inline subquery for a short condition or calculation.

### 20. Why total spend per customer before finding the average?

It gives each customer one value, regardless of how many orders they placed.
