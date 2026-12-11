# Day 1 · Final assessment

Use the `RetailSalesTraining` database. Work independently and submit one SQL statement per question in a single script, with numbered comments. Use the existing data and leave both tables intact. This assessment intentionally has no answer key. A later review will check query results and reasoning before the progress log is updated.

1. **Sales detail.** From `dbo.SaleLine`, return the sale date, product, city and unit price for every line. Sort by date and then sale line ID.
2. **Reporting combinations.** List each distinct city and category combination with at least one sale line. Sort by city and then category.
3. **Stock review.** Return the ID, product, city and quantity for lines in Cork or Limerick, excluding Accessories and keeping quantities of at least two. Make the grouping of the conditions clear.
4. **Campaign window.** Find products ending in `inch` sold in Galway or Dublin from 5 through 12 January 2026. Use `IN`, `BETWEEN` and `LIKE`. Return the ID, product and date.
5. **Largest lines.** Return the top three lines by gross revenue among sales with a unit price of at least €30. Show the ID, product and gross revenue. Use line ID to break ties.
6. **City scorecard.** Return one row per city with sale-line count, total units, minimum and maximum quantity, and average quantity to two decimal places. Sort by city.
7. **Category threshold.** Report gross revenue by category. Keep categories whose aggregate revenue is at least €700. Sort highest first.
8. **Location and category threshold.** Look only at Accessories sold from 4 through 11 January 2026. Return cities with at least three accessory units in that period. Include total accessory units and gross revenue.
9. **Missing customers.** In `dbo.OrderPractice`, return each distinct order ID with a missing customer ID. Use a readable label for the missing value. Add a short SQL comment explaining why `= NULL` would fail.
10. **Average order value.** In `dbo.OrderPractice`, use only order lines with a known customer ID. Report total gross revenue, distinct orders and average order value to two decimal places. Add a short SQL comment explaining the choice of denominator and how the calculation handles zero orders.

When you submit, include a sentence explaining how you decided between `WHERE` and `HAVING` in question 8.
