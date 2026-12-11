# Day 1 · Verified query outputs

The setup ran twice against the existing training database without duplicating seed data. SQL Server Express ran all 12 worked queries, 15 practice solutions, and five case study queries. Result counts and key totals matched their expected values. In the actual output below, `|` separates columns in the same order as the linked query.

These results verify the supplied materials. The independent final assessment has a separate submission and review.

## Worked examples

[Queries](examples.sql)

~~~text
Example 1: SELECT and FROM
1|2026-01-03|Wireless Mouse
2|2026-01-04|USB-C Hub
3|2026-01-05|Monitor 24-inch
Example 2: SELECT DISTINCT
Cork
Dublin
Galway
Limerick
Example 3: WHERE
2|USB-C Hub
7|Monitor 27-inch
11|Office Chair
Example 4: AND, OR and NOT
3|Dublin|Displays
6|Dublin|Furniture
7|Cork|Displays
11|Cork|Furniture
Example 5: IN, BETWEEN and LIKE
7|2026-01-08|Cork|Monitor 27-inch
Example 6: ORDER BY
7|Monitor 27-inch|458.00
11|Office Chair|378.00
5|Office Chair|189.00
Example 7: GROUP BY
Accessories|5|12
Displays|3|4
Furniture|4|10
Example 8: SUM, COUNT, AVG, MIN and MAX
1997.10|12|2.166666|1|4
Example 9: HAVING
Cork|915.00
Galway|400.50
Example 10: WHERE vs HAVING
Cork|378.00
Limerick|189.00
Example 11: Handling NULL values
8|7
1004|Unidentified
~~~

## Practice solutions

[Queries](solutions.sql)

~~~text
Exercise 1
1|2026-01-03|Wireless Mouse
2|2026-01-04|USB-C Hub
3|2026-01-05|Monitor 24-inch
4|2026-01-06|Mechanical Keyboard
5|2026-01-07|Office Chair
6|2026-01-07|Laptop Stand
7|2026-01-08|Monitor 27-inch
8|2026-01-09|Wireless Mouse
9|2026-01-10|Desk Lamp
10|2026-01-11|USB-C Hub
11|2026-01-12|Office Chair
12|2026-01-12|Monitor 24-inch
Exercise 2
Accessories
Displays
Furniture
Exercise 3
2|USB-C Hub|2
7|Monitor 27-inch|2
11|Office Chair|2
Exercise 4
5|2026-01-07|Office Chair
6|2026-01-07|Laptop Stand
7|2026-01-08|Monitor 27-inch
8|2026-01-09|Wireless Mouse
9|2026-01-10|Desk Lamp
Exercise 5
7|Monitor 27-inch|229.00
3|Monitor 24-inch|159.00
12|Monitor 24-inch|159.00
Exercise 6
1|Dublin|Wireless Mouse|3
4|Galway|Mechanical Keyboard|2
Exercise 7
Accessories|5|12
Furniture|4|10
Displays|3|4
Exercise 8
Dublin|4
Limerick|4
Exercise 9
159.00|229.00|182.33
Exercise 10
8|7|1
Exercise 11
1997.10|26
Exercise 12
Office Chair|3|567.00
Monitor 27-inch|2|458.00
Monitor 24-inch|2|318.00
Exercise 13
Cork|915.00|3
Galway|400.50|3
Exercise 14
101|2|327.30
Exercise 15
605.65|5|121.13
~~~

## Retail case study

[Queries](business_case_study.md)

~~~text
Case 1
12|12|4|2026-01-03|2026-01-12|0
Case 2
1997.10|26|12
Case 3
Furniture|10|790.30
Displays|4|776.00
Accessories|12|430.80
Case 4
Cork|3|915.00
Galway|3|400.50
Dublin|4|393.00
Limerick|2|288.60
Case 5
Office Chair|3|567.00
Monitor 27-inch|2|458.00
Monitor 24-inch|2|318.00
~~~
