# Day 1 · Interview questions

Aim for about 20–40 seconds per answer. Use the wording as a guide and practise explaining it in your own words. Pause after your business example to give the interviewer room to follow up.

## 1. What do SELECT and FROM do?

- **What it is:** SELECT chooses what appears in the result. FROM names the table that supplies the data.
- **Where I use it:** I use them to pull fields such as sale date and product from a sales table.
- **Why it helps:** Choosing just the columns I need makes the query easier to read and the result easier to check.

**Follow-up:** What happens with SELECT *?

## 2. What does SELECT DISTINCT do?

- **What it is:** It returns one copy of each unique combination of selected values.
- **Where I use it:** I use it when the business asks for a list of cities that recorded a sale. Selecting city and category would return unique pairs.
- **Why it helps:** It gives a clean list and makes it important to choose what each row should represent.

**Follow-up:** Can DISTINCT hide a data-quality problem?

## 3. What does WHERE do?

- **What it is:** WHERE tests a condition on each row and keeps the rows where the condition is true.
- **Where I use it:** I use it to pick sales from a specific date range or location before building a report.
- **Why it helps:** It makes the scope clear and ensures the totals are calculated from the right set of records.

**Follow-up:** How do you filter a date column for one month?

## 4. How do AND, OR and NOT work?

- **What it is:** AND needs both conditions, OR needs at least one, and NOT reverses a true or false condition.
- **Where I use it:** For a sales review, I might pick Cork or Dublin, then use AND to apply a category rule to both.
- **Why it helps:** Parentheses make that intent clear and prevent including records from the wrong group.

**Follow-up:** If you omit parentheses, which runs first: AND or OR?

## 5. When would you use IN?

- **What it is:** IN tests whether a value matches one of the values in a list.
- **Where I use it:** I use it when a report covers several named cities, such as Cork, Dublin and Galway.
- **Why it helps:** It keeps a list of allowed values in one place, which makes the query shorter and easier to update than several repeated comparisons.

**Follow-up:** What happens with NOT IN if the list includes NULL?

## 6. How does BETWEEN work?

- **What it is:** BETWEEN checks a range and includes both the lower and upper values.
- **Where I use it:** It works well for numbers or dates when both endpoints should count. For a timestamp, I often use an exclusive upper limit on the next day.
- **Why it helps:** Checking the endpoints prevents losing records on the last day of a report.

**Follow-up:** How would you include all times on the last day?

## 7. What does LIKE do?

- **What it is:** LIKE matches a text pattern. A percent sign can represent any number of characters, and an underscore represents one.
- **Where I use it:** I use it to find a product name that starts with Monitor when I don’t know every product name.
- **Why it helps:** It lets me search by a known part of the name and check candidate records.

**Follow-up:** What is the difference between `N'Monitor%'` and `N'%Monitor'`?

## 8. How do you sort and select the top results?

- **What it is:** ORDER BY controls the order of the result, and TOP sets how many rows SQL Server returns.
- **Where I use it:** For a top-products report, I sort sales from highest to lowest, then use the product name or ID to break ties.
- **Why it helps:** The tie-breaker gives a repeatable result when two products have the same sales.

**Follow-up:** What can happen with TOP without ORDER BY?

## 9. What does GROUP BY do?

- **What it is:** GROUP BY puts rows with the same value together so I can return one summary row per group.
- **Where I use it:** I use it for reports such as units sold per category or sales per city.
- **Why it helps:** It helps me match the output to the business question. I first decide whether each result row represents a city, category or some combination.

**Follow-up:** Why can’t you select an ungrouped column without aggregating it?

## 10. When do you use SUM, AVG, MIN and MAX?

- **What it is:** SUM adds values, AVG calculates their average, and MIN and MAX find the smallest and largest values.
- **Where I use it:** In retail I can sum line revenue, average line quantities and find the range of unit prices.
- **Why it helps:** Each function answers a different question. I check the unit and the level of detail before choosing one.

**Follow-up:** Why cast an integer before using AVG in SQL Server?

## 11. How do COUNT(*), COUNT(column) and COUNT(DISTINCT column) differ?

- **What it is:** COUNT star counts rows. COUNT of a column counts known values, and COUNT DISTINCT counts unique known values.
- **Where I use it:** On a table with lines, I use COUNT DISTINCT OrderID for order count, and COUNT CustomerID to count lines with a recorded ID.
- **Why it helps:** This keeps line counts, orders and customer coverage separate.

**Follow-up:** How would you count records with a missing customer ID?

## 12. What is HAVING?

- **What it is:** HAVING filters groups based on a condition, often a calculated total.
- **Where I use it:** If I group by city, I can keep only cities with at least four hundred euro in sales.
- **Why it helps:** It lets me apply a business threshold after calculating all the rows in each group, which keeps the calculation correct.

**Follow-up:** Can you use the SELECT alias for a total in HAVING in SQL Server?

## 13. What is the difference between WHERE and HAVING?

- **What it is:** WHERE filters rows going into the calculation. HAVING filters the groups that come out.
- **Where I use it:** I can use WHERE to choose Furniture and HAVING to keep cities with enough furniture revenue.
- **Why it helps:** That distinction matters because excluding a single sale line and excluding a city total are different business decisions.

**Follow-up:** How would you apply both a date filter and a revenue threshold?

## 14. How do you handle NULL values?

- **What it is:** NULL means I don’t know the value. I use IS NULL to find it and COALESCE to display a readable label if needed.
- **Where I use it:** I might label an order Unidentified when its customer ID is missing.
- **Why it helps:** That makes the gap visible without treating a missing ID as a confirmed customer or a missing measurement as zero.

**Follow-up:** How do NULL values affect AVG and COUNT?

## 15. How would you calculate average order value?

- **What it is:** I define it as total in-scope revenue divided by the number of distinct orders in the same scope.
- **Where I use it:** On a line-level table, I sum quantity times price and count distinct order IDs. I use NULLIF to handle a zero order count.
- **Why it helps:** It helps compare purchasing levels without confusing a sale line with an order.

**Follow-up:** How would you handle returns or cancelled orders?
