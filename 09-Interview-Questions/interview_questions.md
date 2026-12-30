# Day 8 interview questions

Answer each question out loud, then compare your explanation with the sample answer.

## 01. What do you check when a label appears twice?

Check every field in GROUP BY. The report may group by a second field that is missing from the output.

## 02. Why can COUNT(*) show one for an order without a capture?

A left join keeps the order with empty payment fields. COUNT(*) counts that row. Counting the payment ID gives zero.

## 03. Why can moving a filter from ON to WHERE change a left join?

ON controls which right-side rows match. WHERE can remove the unmatched rows after the join.

## 04. Why is SUM(DISTINCT amount) risky after a join?

It removes equal amounts even when they belong to separate sales. Fix the extra rows using the business key.

## 05. When is a ratio of sums appropriate?

Use it for the share of total value, such as captured euros divided by sales euros. Larger orders contribute more to both totals.

## 06. What is the difference between zero and NULL in a rate?

Zero can mean there were eligible sales and no captures. NULL can mean there were no eligible sales, so the rate is undefined.

## 07. What happens when a NOT IN list contains NULL?

For values with no known match, SQL cannot confirm that they differ from every value. WHERE drops those unknown results.

## 08. Why can daily unique customer counts exceed the monthly unique count when added?

A customer can shop on multiple days. Count distinct customer IDs across the full month to measure monthly reach.

## 09. How would you check whether a report excludes an unpaid order?

Trace one known unpaid order from the base table through each join and filter. The first step where it disappears points to the problem.

## 10. What should you say before explaining a KPI change?

State the period, row grain, numerator, and denominator. Then describe the result and an edge case you checked.
