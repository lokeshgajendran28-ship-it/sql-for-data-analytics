# Day 3 · SQL Aggregations and Business Reporting

Run `setup.sql` in the same SQL Server session as the examples. The seed contains fictional Irish retail orders. `#facts` has one row per order, `#sales` has one row per canonical line, and `#raw` has one row per import. Amounts are EUR. Use [the captured SQL output](verified_outputs.md) to check each example.

## 1. COUNT()

Count rows with `COUNT(*)` or populated values with `COUNT(column)`.

```sql
SELECT COUNT(*) AS Orders, COUNT(CustomerID) AS IdentifiedOrders FROM #facts;
```

[Query output E01](verified_outputs.md#e01).

**Business use.** Measure order intake and customer identification coverage.

**Interview answer.** “I use COUNT star for every row and COUNT of a column for rows that have a value.”

**Common mistake.** Counting a nullable field and calling it the total.

## 2. COUNT(DISTINCT)

Count different non-NULL values once.

```sql
SELECT COUNT(DISTINCT CustomerID) AS KnownBuyers FROM #facts WHERE Status = 'Completed';
```

[Query output E02](verified_outputs.md#e02).

**Business use.** Count identified buyers who completed a purchase.

**Interview answer.** “I count each known customer once even if they ordered several times.”

**Common mistake.** Treating NULL as one unique customer.

## 3. SUM()

Add numeric values. NULL inputs are skipped.

```sql
SELECT SUM(OrderNet) AS Revenue FROM #facts WHERE Status = 'Completed';
```

[Query output E03](verified_outputs.md#e03).

**Business use.** Report recognised net sales.

**Interview answer.** “I sum the completed order amounts after applying line discounts.”

**Common mistake.** Adding header amounts after joining to multiple lines.

## 4. AVG()

Divide the sum by the count of non-NULL values.

```sql
SELECT CAST(AVG(OrderNet) AS decimal(14,2)) AS AOV FROM #facts WHERE Status = 'Completed';
```

[Query output E04](verified_outputs.md#e04).

**Business use.** Measure average order value at one row per order.

**Interview answer.** “I average completed order totals so each order gets one vote.”

**Common mistake.** Averaging line amounts or relying on integer division.

## 5. MIN() and MAX()

Find the smallest and largest non-NULL value.

```sql
SELECT MIN(OrderNet) AS Smallest, MAX(OrderNet) AS Largest FROM #facts WHERE Status = 'Completed';
```

[Query output E05](verified_outputs.md#e05).

**Business use.** Spot sales at the low and high ends for review.

**Interview answer.** “I use MIN and MAX to find the endpoints. I need another step to return the matching orders.”

**Common mistake.** Assuming MAX also returns the associated customer.

## 6. GROUP BY

Return one result per distinct grouping value.

```sql
SELECT Status, COUNT(*) AS Orders FROM #facts GROUP BY Status ORDER BY Status;
```

[Query output E06](verified_outputs.md#e06).

**Business use.** Review the distribution of orders by status.

**Interview answer.** “I group by status when I need one row for each status.”

**Common mistake.** Selecting an ungrouped detail column alongside an aggregate.

## 7. GROUP BY multiple columns

Return one result per distinct combination of grouping values.

```sql
SELECT MonthStart, Status, COUNT(*) AS Orders FROM #facts GROUP BY MonthStart, Status ORDER BY MonthStart, Status;
```

[Query output E07](verified_outputs.md#e07).

**Business use.** See which statuses contribute to each month's order volume.

**Interview answer.** “I group by month and status to get one row per month and status pair.”

**Common mistake.** Assuming this automatically returns month subtotals.

## 8. HAVING

Filter groups using their aggregate values.

```sql
SELECT Region, SUM(OrderNet) AS Revenue FROM #facts WHERE Status = 'Completed' GROUP BY Region HAVING SUM(OrderNet) >= 300 ORDER BY Region;
```

[Query output E08](verified_outputs.md#e08).

**Business use.** Find regions that reached a revenue target.

**Interview answer.** “I use HAVING when the condition depends on the total for a group.”

**Common mistake.** Putting SUM directly in WHERE.

## 9. WHERE vs HAVING

Use WHERE before grouping and HAVING after grouping.

```sql
SELECT Region, COUNT(*) AS CompletedOrders FROM #facts WHERE Status = 'Completed' GROUP BY Region HAVING COUNT(*) >= 3 ORDER BY Region;
```

[Query output E09](verified_outputs.md#e09).

**Business use.** Report regions with enough completed orders for comparison.

**Interview answer.** “WHERE chooses which orders enter the calculation. HAVING chooses which regional totals appear.”

**Common mistake.** Filtering status after grouping when the intended count is completed orders only.

## 10. CASE WHEN

Return a value based on the first condition that matches.

```sql
SELECT OrderID, CASE WHEN Status = 'Completed' THEN 'Recognised' ELSE 'Excluded' END AS RevenueTreatment FROM #facts ORDER BY OrderID;
```

[Query output E10](verified_outputs.md#e10).

**Business use.** Label each order for finance review.

**Interview answer.** “I use CASE to turn a business rule into a label or a value.”

**Common mistake.** Forgetting ELSE when an unmatched row needs an explicit label.

## 11. Conditional aggregation

Put a CASE expression inside an aggregate to calculate several measures over the same rows.

```sql
SELECT COUNT(*) AS TotalOrders, SUM(CASE WHEN Status = 'Completed' THEN 1 ELSE 0 END) AS CompletedOrders FROM #facts;
```

[Query output E11](verified_outputs.md#e11).

**Business use.** Display total and completed orders side by side.

**Interview answer.** “I sum one for every completed order and zero for the others.”

**Common mistake.** Using COUNT with ELSE 0, which counts the zeros too.

## 12. NULL handling

NULL represents missing information. Use COALESCE only where the business rule justifies a replacement.

```sql
SELECT COUNT(*) - COUNT(Discount) AS MissingDiscounts, SUM(COALESCE(Discount, 0)) AS TotalDiscount FROM #sales;
```

[Query output E12](verified_outputs.md#e12).

**Business use.** Treat absent discounts as zero while keeping a count for data quality.

**Interview answer.** “I turn a missing discount into zero because that is the feed rule. I keep unknown customers separate.”

**Common mistake.** Replacing every unknown value with zero and changing the meaning of averages.

## 13. Date-based aggregation

Group by a month-start date so different years stay separate.

```sql
SELECT MonthStart, SUM(OrderNet) AS Revenue FROM #facts WHERE Status = 'Completed' GROUP BY MonthStart ORDER BY MonthStart;
```

[Query output E13](verified_outputs.md#e13).

**Business use.** Show revenue by active sales month.

**Interview answer.** “I group by the full month-start date. I join to a calendar when empty months must appear.”

**Common mistake.** Grouping by month number alone and merging years.

## 14. Revenue and KPI calculations

Apply the status and detail rules first. Divide by the correct population and guard against zero.

```sql
SELECT SUM(OrderNet) AS Revenue, COUNT(*) AS CompletedOrders, CAST(SUM(OrderNet) / NULLIF(COUNT(*), 0) AS decimal(14,2)) AS AOV FROM #facts WHERE Status = 'Completed';
```

[Query output E14](verified_outputs.md#e14).

**Business use.** Report recognised revenue and average order value together.

**Interview answer.** “I divide recognised revenue by completed orders and check that each completed order has a known total.”

**Common mistake.** Counting line items in the denominator or including cancelled sales.

## 15. ROLLUP and GROUPING SETS

ROLLUP adds hierarchical subtotals. GROUPING SETS lists the totals and detail levels you want. GROUPING identifies subtotal NULLs.

```sql
SELECT CASE WHEN GROUPING(Region) = 1 THEN 'All regions' ELSE COALESCE(Region, 'Unknown') END AS RegionLabel, SUM(OrderNet) AS Revenue FROM #facts WHERE Status = 'Completed' GROUP BY ROLLUP(Region) ORDER BY GROUPING(Region), Region;
GO
-- E16 - GROUPING SETS
SELECT MonthStart, CASE WHEN GROUPING(Region) = 1 THEN 'All regions' ELSE COALESCE(Region, 'Unknown') END AS RegionLabel, SUM(OrderNet) AS Revenue FROM #facts WHERE Status = 'Completed' GROUP BY GROUPING SETS ((MonthStart), (Region), ()) ORDER BY GROUPING(MonthStart), MonthStart, GROUPING(Region), Region;
```

[Query output E15](verified_outputs.md#e15) and [E16](verified_outputs.md#e16).

**Business use.** Produce monthly totals, regional totals and a grand total from the same eligible orders.

**Interview answer.** “I use ROLLUP for a hierarchy and GROUPING SETS when I want to pick the reporting levels.”

**Common mistake.** Treating an unknown region and a grand-total row as the same thing.
