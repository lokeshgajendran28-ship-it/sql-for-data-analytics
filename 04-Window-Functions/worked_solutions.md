# Worked solution notes

Each note corresponds to a fully worked statement in [solutions.sql](solutions.sql). The [execution log](verified_outputs.md) records row counts and actual values.

### Q01 · Keep receipt detail beside the company average

Use an empty window over receipt revenue.

### Q02 · Show monthly revenue beside each receipt

Partition the sum on the receipt month.

### Q03 · Count receipts by category without collapsing rows

Count all rows in each category partition.

### Q04 · Check discount reporting by product

Count only known discounts, including recorded zeros.

### Q05 · Number receipts from newest to oldest in each region

Use SaleID to settle equal dates.

### Q06 · Rank January receipts by quantity with gaps

Use quantity alone to define peers.

### Q07 · Assign consecutive quantity bands to January receipts

Use DENSE_RANK so each distinct quantity is one band.

### Q08 · Show each region's previous month revenue

Use the complete month grid and retain the opening NULL.

### Q09 · Show each region's following month revenue

Use LEAD and leave the final month open-ended.

### Q10 · Compare each receipt with its category average

Partition the receipt average by category.

### Q11 · Build a regional year-to-date revenue series

Add months from the start of each regional partition.

### Q12 · Smooth each region's revenue over three months

Include the current month and up to two prior months.

### Q13 · Find exactly two highest-value receipts per category

Rank in a CTE and filter after the window runs.

### Q14 · Find all receipts in the two highest distinct revenue bands per category

Dense ranks retain every tie at the cutoff.

### Q15 · Identify replayed sale IDs and the import to discard

Keep the earliest ImportID within each business key.

### Q16 · Show the earliest recorded purchase date for each receipt's customer

Order customer history with the receipt key as a tie-breaker.

### Q17 · Show the most recent product bought by each receipt's customer

Extend LAST_VALUE to the end of each customer's history.

### Q18 · Create four prospecting tiers using lifetime units

Aggregate first, then bucket customers with a stable tie-breaker.

### Q19 · Find the elapsed days until each customer's next purchase

Use LEAD before DATEDIFF and keep the final gap unknown.

### Q20 · Show each region's share of company monthly revenue

Divide each regional figure by its same-month company total.

### Q21 · Report month-over-month revenue growth by region

Lag a complete month series. A zero or missing baseline leaves growth undefined.

### Q22 · Create a three-month baseline that excludes the current month

Use an explicit trailing frame and report deviations only when three prior months exist.

### Q23 · Find every top-performing region per month

Use competition rank so a monthly tie stays visible.

### Q24 · Find the products that first bring cumulative category revenue to 80 percent

Compute cumulative revenue at product grain. Include the crossing product.

### Q25 · Remove repeated imports from a scratch copy and reconcile revenue

Delete later imports only, then compare the retained count and sales value to the clean feed.

### Q26 · Create a customer reactivation list at year end

Take the latest receipt and apply a 20-day inactivity threshold as of December 31.

### Q27 · Track sales recovery following an inactive regional month

Use LAG on the full calendar, then filter for a zero-to-positive transition.

### Q28 · Measure the change in each region's share between January and December

Compute same-month denominators before comparing endpoints within a region.

### Q29 · Audit stretches of consecutive calendar months with sales

Use row numbering on active months to form consecutive-month groups.

### Q30 · Quantify each category's contribution to the October-to-November lift

Aggregate endpoints by category before calculating the share of the total change.
