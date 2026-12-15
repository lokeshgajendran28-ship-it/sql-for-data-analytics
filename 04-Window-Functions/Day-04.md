# Day 4 · Adding context without losing the receipt

The fixture covers January through December 2025 across East, South and West. I use one row per receipt for purchase analysis and one row per region and calendar month for trend analysis. April has no West receipts, so the calendar includes a zero for April. The raw import contains three replays. A missing discount field means the discount was unreported.

## Window functions in the retail report

| Concept | How I use it | Worked SQL |
| --- | --- | --- |
| `OVER()` | With empty parentheses, a window aggregate reads all rows available at that stage and repeats the answer on every result row. | E01 |
| `PARTITION BY` | Reset a total, average or ranking each time the partition key changes. A regional total measures each region independently. | E02 |
| Window `ORDER BY` | Choose the sequence the function uses. Add an outer `ORDER BY` to control how the result is displayed. | E03 |
| `ROW_NUMBER()` | Give every row a unique sequence within the partition. Use a unique tie-breaker when the sequence decides which row survives. | E03, Q13 |
| `RANK()` | Give equal values the same place and skip places after a tie. Use this for a competition-style leaderboard. | E04 |
| `DENSE_RANK()` | Give equal values the same place and advance one place per distinct value. Use this for value bands. | E04, Q14 |
| `LAG()` | Read a value from a previous row, such as the prior calendar month. The first row normally has no prior value. | E05 |
| `LEAD()` | Read a value from a later row, such as the next purchase date. The last row normally has no next value. | E05, Q19 |
| `NTILE()` | Split ordered rows into buckets with sizes that differ by at most one. Earlier buckets receive extra rows, and tied values can span buckets. | E06 |
| `SUM() OVER` | Add values across the partition or frame while keeping detail rows available. | E01, Q11 |
| `AVG() OVER` | Average known values. A receipt average gives each receipt equal weight. A monthly average first needs one row per month. | E07, Q12 |
| `COUNT() OVER` | Count every row with `COUNT(*)` or known values with `COUNT(column)`. Zero is a known value. | E07, Q04 |
| `FIRST_VALUE()` | Return the value at the first ordered row in the frame. Use a stable sequence when dates tie. | E08 |
| `LAST_VALUE()` | Return the value at the last ordered row in the frame. Extend the frame through `UNBOUNDED FOLLOWING` to read the partition's final row. | E08 |
| `ROWS` and `RANGE` | `ROWS` works by position. `RANGE` includes ordering peers at a current-row boundary. SQL Server supports offsets such as two preceding only with `ROWS`. | E09 |
| Running totals and moving averages | Sum from the start of the partition for a running total. Average the current month and two prior calendar rows for a three-month trend. | Q11–Q12 |
| Top N per group | Rank inside each group in a CTE and filter in the outer query. Choose whether the cutoff keeps ties. | Q13–Q14 |
| Duplicate identification and removal | Partition by the sale's business key and order by import ID. Preview positions above one and delete from a scratch copy. | Q15, Q25 |
| Month-over-month growth | Subtract the prior month's revenue and divide by it. Use a full calendar and `NULLIF` so a zero baseline returns an undefined percentage. | Q21 |
| `GROUP BY` and windows | Grouping changes the grain. A window adds context to the rows it receives. I group first for monthly sales, then apply windows for trends. | E02, E10, C02 |

[E01–E10 lesson examples](examples.sql) · [Q01–Q30 worked SQL](solutions.sql) · [Actual results](verified_outputs.md)

## Which ranking function should I use?

| Ordered revenues | ROW_NUMBER with an ID tie-breaker | RANK | DENSE_RANK |
| --- | ---: | ---: | ---: |
| 50 | 1 | 1 | 1 |
| 50 | 2 | 1 | 1 |
| 30 | 3 | 3 | 2 |

I use `ROW_NUMBER` when a report requires exactly two receipts, `RANK` for competition placement, and `DENSE_RANK` for the two highest distinct revenue values. Adding an ID to the ranking criteria for `RANK` or `DENSE_RANK` changes the definition of a tie. Put that ID in the final display order when peers should share rank.

## Common mistakes and troubleshooting

- A window alias is unavailable to the same query's `WHERE`. Compute it in a CTE or derived table and filter outside.
- When a running total jumps by several receipts at once, inspect peers in the order key. For supported aggregates with an ordered window and no explicit frame, SQL Server defaults to `RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW`. Use a stable key and `ROWS` for receipt-by-receipt accumulation.
- When `LAST_VALUE` mirrors a row's value, inspect the frame ending. Include the whole partition for a final-history value.
- A calendar gap can make `LAG` jump months. Include the calendar months before lagging and preserve known zero sales separately from unavailable data.
- A blank growth value can mean either a missing prior month or a zero base. Display the baseline with the percentage so the reader can tell which happened.
- When totals inflate, check receipt counts after joining and confirm dimension keys are unique. Replays inflate measures even if every displayed total looks plausible.
- When repeating queries in SSMS, keep setup and analysis in one connection. If temporary tables are missing, rerun setup there.

## What I’m taking forward

The grain decides what each window can tell me. The order and frame determine which rows count as context. In a business report I would spell out the tie policy, retain the prior-period denominator and reconcile totals before interpreting movement.

## Day 5 learning objectives

I’ll use subqueries and CTEs to break a report into smaller, checkable steps and cover the Day 3 topics still awaiting guided work. I’ll compare scalar and correlated subqueries, practise `EXISTS` and `NOT EXISTS` with NULL-bearing sources, and reconcile row counts and revenue after a multi-step transformation. I’ll explain the grain of each CTE before I combine it with other data.
