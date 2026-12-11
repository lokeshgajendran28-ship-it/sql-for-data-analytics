# Day 1 · Query a retail sales table

**Goal:** Build a small table, then answer basic questions about its sales.

Run the [setup script](setup-retail-sales.sql) before opening the [worked examples](Day-01-examples.sql). The sample has 12 fictional sale lines across Dublin, Cork, Galway and Limerick.

| SQL clause or statement | In plain English |
| --- | --- |
| `CREATE TABLE` | Define the table, its columns and the rules each row must follow. |
| `INSERT` | Add rows. Name the target columns so the order of the values is clear. |
| `SELECT` | Choose which columns or calculations to return. |
| `WHERE` | Keep individual rows that satisfy a condition. |
| `ORDER BY` | Sort the returned rows. Use a second column to break ties when order matters. |
| `GROUP BY` | Put rows with the same value together so you can calculate one result per group. |
| `HAVING` | Keep groups that satisfy a condition after aggregation. |

The setup uses `IDENTITY` to assign a unique line ID, `date` for the sale day and `decimal(9,2)` for the unit price in euro. Look at its `CREATE TABLE` and `INSERT` before running the queries.

A line's gross sales are `Quantity * UnitPriceEUR`. Use `SUM(Quantity)` for units sold and `COUNT(*)` for the number of sale lines. These are different measures.

To answer “Which cities sold at least three units of furniture?”, use `WHERE` to keep furniture rows, `GROUP BY` to group by city, and `HAVING` to test the total for each city. The last worked example follows that sequence.

Next, try the [practice exercises](Day-01-exercises.md) and check your answers with the [solutions](Day-01-solutions.sql).
