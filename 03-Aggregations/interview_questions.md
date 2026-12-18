# SQL interview practice

### 1. How do COUNT star and COUNT of a column differ?

I use COUNT star for every row and COUNT of a column for rows that have a value.

### 2. When would you use COUNT DISTINCT?

I count each known customer once even if they ordered several times.

### 3. How do you use SUM in a sales report?

I sum the completed order amounts after applying line discounts.

### 4. How do you calculate average order value with AVG?

I average completed order totals so each order gets one vote.

### 5. What do MIN and MAX return?

I use MIN and MAX to find the endpoints. I need another step to return the matching orders.

### 6. How does GROUP BY change the result?

I group by status when I need one row for each status.

### 7. What happens when you group by two columns?

I group by month and status to get one row per month and status pair.

### 8. What is HAVING used for?

I use HAVING when the condition depends on the total for a group.

### 9. How do WHERE and HAVING work together?

WHERE chooses which orders enter the calculation. HAVING chooses which regional totals appear.

### 10. When do you use CASE WHEN?

I use CASE to turn a business rule into a label or a value.

### 11. How do you count one status inside a larger report?

I sum one for every completed order and zero for the others.

### 12. How do you treat missing discounts?

I turn a missing discount into zero because that is the feed rule. I keep unknown customers separate.

### 13. How do you group orders by month?

I group by the full month-start date. I join to a calendar when empty months must appear.

### 14. How do you calculate revenue and AOV together?

I divide recognised revenue by completed orders and check that each completed order has a known total.

### 15. How do ROLLUP and GROUPING SETS differ?

I use ROLLUP for a hierarchy and GROUPING SETS when I want to pick the reporting levels.

### 16. What is the grain of a query result?

It's what one row represents. In a monthly report, I might want each row to represent one month.

### 17. Why can a join inflate revenue?

If I join an order total to three order lines, that total appears three times. I aggregate using the right grain before I join.

### 18. Why is SUM(DISTINCT amount) a poor replay fix?

Two valid sales can have the same value. I remove replays using the source line ID.

### 19. How do you include a month with no orders?

I start from a calendar and left join the orders. Then I count the order ID so the empty calendar row counts as zero.

### 20. What is the difference between zero revenue and NULL AOV?

An empty month has zero recognised revenue. Average order value is undefined when there are no completed orders.

### 21. How do you calculate a completion rate?

I divide completed orders by all orders in the same scope. I use decimal arithmetic and return NULL when there are no orders.

### 22. How do you calculate monthly growth?

I subtract the previous month's revenue from the current month's revenue and divide by the previous month. With a zero or missing baseline, I report growth as unavailable.

### 23. How do you check that a revenue report is accurate?

I calculate the total at line level and again at order level using the same rules. I compare the totals and check for missing detail.

### 24. How do you deal with NULLs in a subtotal report?

I use GROUPING to find subtotal rows. If GROUPING returns zero for a NULL region, that row represents orders whose region is unknown.

### 25. How would you explain a sales drop without assuming its cause?

I'd state the size of the drop and identify which groups contributed. I'd check order counts, stock and feed completeness before saying what caused it.

## 30-minute English communication practice

| Time | Activity | Speaking prompt |
| --- | --- | --- |
| 0–5 min | Warm up | Explain what one row represents in the raw feed, clean lines and order facts. Give one example of a join that changes the grain. |
| 5–12 min | Explain SQL aloud | Answer questions 1, 9, 11 and 15 in 45 seconds each. Repeat each answer once with a retail example and one common mistake. |
| 12–20 min | Present the scorecard | Give a two-minute update that covers revenue, completions, AOV and the strongest revenue month. Replay it and replace vague descriptions with precise numbers. |
| 20–26 min | Handle follow-ups | Explain why March can have orders with zero revenue, why April's growth is unavailable and why two equal-value sales can both be valid. |
| 26–30 min | Record and review | Record a 60-second handover with one finding, one data-quality issue and one next check. Note one wording improvement. |

Try this opening. “Across the five months, we recorded 12 orders. Seven completed and generated €655 in net revenue. April led with €290. March had one cancelled order, so its zero revenue leaves April without a usable growth baseline.”

On playback, check that you state the reporting period, say which orders count toward revenue and explain any missing figure in plain English.
