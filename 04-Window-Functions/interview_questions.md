# Window functions · Interview practice

1. **What is a window function?** I use it to calculate something across related rows while keeping the detail of each row.
2. **How is a window different from GROUP BY?** If I group by region I get one row per region. A window can show the regional total on every receipt.
3. **What does OVER() mean?** For a window aggregate with empty parentheses, all rows available to the query form one window.
4. **What does PARTITION BY do?** It restarts the calculation for each group, like calculating a separate running total per region.
5. **How does window ORDER BY differ from the final ORDER BY?** The window order drives the calculation. The final order controls what I see when I read the output.
6. **When would you use ROW_NUMBER?** I use it when I need one row per key, such as the most recent receipt per customer.
7. **How does RANK handle ties?** Two rows can share first place. The next row then gets third place.
8. **How does DENSE_RANK handle ties?** Two rows can share first place and the next distinct value gets second place.
9. **How do you make a row number repeatable?** I include enough ordering columns to uniquely identify a row within the partition.
10. **How would you keep ties in a ranking?** I order the ranking function by the business metric alone. I can still order the final display by an ID.
11. **What does LAG do?** It pulls a value from an earlier row so I can compare the current month with the previous one.
12. **What does LEAD do?** It gets a value from a following row. I can use it to measure time until the next purchase.
13. **What happens when LAG has no previous row?** It usually returns NULL. I can provide a default for an out-of-range row if there is a business reason.
14. **What does NTILE do?** It distributes sorted rows into nearly equal-sized buckets. Two customers with the same spend can land in different buckets.
15. **How do you get a running total?** I order the rows and use SUM with a frame from the start of the partition to the current row.
16. **How do you get a three-month moving average?** I first build one row per calendar month and average the current row plus two preceding rows.
17. **What is the difference between ROWS and RANGE?** ROWS counts positions. RANGE can bring in all peers with the same order value at the current boundary.
18. **Why might LAST_VALUE return the current value?** The default frame can end at the current row or its peers. I extend it to the end of the partition to get the final value.
19. **What does FIRST_VALUE return?** It returns the expression from the first ordered row in the frame, which can itself contain NULL.
20. **How does COUNT treat NULL?** COUNT of a column skips NULL. COUNT star counts the rows.
21. **What does AVG do with missing values?** It averages the known values. I only replace a missing value with zero when zero represents the business event.
22. **Can you filter directly on a window expression in WHERE?** I calculate the window in a CTE or subquery and filter the result outside it.
23. **How would you implement top three per group?** I partition the ranking by group and filter to positions up to three. The choice of ranking function depends on the tie policy.
24. **How would you remove duplicate imports?** I confirm the business key, choose which row to preserve with a stable import order and reconcile the remaining count and revenue.
25. **How do you handle month-over-month growth from zero?** I show the prior value and use NULLIF on the denominator. The percentage is undefined and the euro change can still be reported.
