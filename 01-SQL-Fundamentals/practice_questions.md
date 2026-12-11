# Day 1 · Practice questions

Run [setup.sql](setup.sql) and use `RetailSalesTraining`. Unless a question names `dbo.OrderPractice`, use `dbo.SaleLine`. Work through the questions independently before opening [solutions.sql](solutions.sql).

## Beginner

1. Return the sale line ID, date and product from `dbo.SaleLine`. Sort by line ID.
2. List the distinct categories in alphabetical order.
3. Show the line ID, product and quantity for sales in Cork.
4. Find sales dated 7 to 10 January 2026 inclusive. Sort by date and line ID.
5. Find product names starting with Monitor and sort them by unit price, highest first. Break ties by line ID.

## Intermediate

6. Find Dublin or Galway sale lines outside Furniture with at least two units.
7. Report sale lines and units sold by category. Sort by total units from highest to lowest.
8. Find cities with at least four accessory units. Filter to Accessories before grouping.
9. Find the lowest, highest and average unit price among Displays lines. Report the average to two decimals. Give each line equal weight.
10. From `dbo.OrderPractice`, count all lines and lines with a known customer ID. Find the missing count from their difference.

## Business scenarios

11. **Total revenue.** Calculate overall gross sales in euro and total units from `dbo.SaleLine`. Use quantity × unit price for each line.
12. **Product performance.** Rank the three products with the highest gross sales in `dbo.SaleLine`. Include units sold and break revenue ties by product name.
13. **Regional sales.** Treat city as a location grouping. Report gross sales and sale lines for cities with at least €400 in sales.
14. **Customer purchasing behaviour.** Use `dbo.OrderPractice` to identify known customers who placed at least two distinct orders. Show customer ID, order count and gross sales. Exclude missing customer IDs.
15. **Average order value.** Calculate total sales, distinct orders and average order value in `dbo.OrderPractice`. Include the unidentified order. Use `NULLIF` on the denominator so an empty result never divides by zero.

In the order fixture, `OrderID` can occur on several lines. Count distinct orders when the metric is at order level. An unidentified customer can still have a valid order.
