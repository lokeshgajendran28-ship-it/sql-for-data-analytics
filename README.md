# SQL for Data Analytics

Practical exercises for learning SQL Server through retail reporting. The examples use T-SQL and a small fictional dataset priced in euro. Each row represents one product line on a sale.

## Start here

1. Open a SQL Server 2016 or later connection in SQL Server Management Studio (SSMS) or use `sqlcmd`.
2. Run [setup-retail-sales.sql](01-SQL-Fundamentals/setup-retail-sales.sql) once. It creates `RetailSalesTraining` and seeds `dbo.SaleLine`. The setup requires permission to create a database and leaves an existing training table intact.
3. Read the [Day 1 lesson](01-SQL-Fundamentals/Day-01.md) and run the [worked examples](01-SQL-Fundamentals/Day-01-examples.sql).
4. Try the [practice exercises](01-SQL-Fundamentals/Day-01-exercises.md), then check the [separate solutions](01-SQL-Fundamentals/Day-01-solutions.sql).

Run scripts in order against a SQL Server instance. With `sqlcmd`, use `-i` to point to a script and `-b` to return a nonzero exit code for SQL errors. In SSMS, open each SQL file and select **Execute**.

## Learning path

| Section | Status |
| --- | --- |
| [SQL Fundamentals](01-SQL-Fundamentals/) | Day 1 materials available |
| [Joins](02-Joins/) | Planned |
| [Aggregations](03-Aggregations/) | Planned |
| [Subqueries](04-Subqueries/) | Planned |
| [Common Table Expressions](05-CTEs/) | Planned |
| [Window Functions](06-Window-Functions/) | Planned |
| [Data Cleaning](07-Data-Cleaning/) | Planned |
| [Business Case Studies](08-Business-Case-Studies/) | Planned |
| [Interview Questions](09-Interview-Questions/) | Planned |

**Lokesh Gajendran** · [LinkedIn](https://www.linkedin.com/in/lokesh-gajendran/) · [Portfolio](https://lokeshgajendran28-ship-it.github.io/)
