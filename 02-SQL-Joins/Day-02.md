# Day 2 · SQL Joins

I’m using a fictional Irish retailer to practise combining order, product, customer and staffing data. Before writing each query, I decide what one output row should represent and which records the business needs to see even when no match exists.

## The retail database

| Table | One row represents | Primary key | References |
| --- | --- | --- | --- |
| Customers | A registered customer | CustomerID | |
| Orders | An order header | OrderID | CustomerID → Customers, EmployeeID → Employees (optional) |
| OrderDetails | A product line on an order | OrderID + LineNumber | OrderID → Orders, ProductID → Products |
| Products | A product in the catalogue | ProductID | |
| Employees | An employee | EmployeeID | DepartmentID → Departments (optional), ManagerID → Employees (optional) |
| Departments | A department | DepartmentID | |

An order can have many lines. A product can appear on many lines, so OrderDetails connects orders and products through two one-to-many relationships. I use OrderDetails.UnitPrice for sales because it records what was charged. Products.ListPrice is the current catalogue price.

## Choosing a join

| Join | Rows I keep | Business example |
| --- | --- | --- |
| INNER | Matching pairs | Attach products to order lines |
| LEFT | Matching pairs and every unmatched left row | Keep catalogue products with zero sales |
| RIGHT | Matching pairs and every unmatched right row | Keep departments with no assigned employees |
| FULL OUTER | Matching pairs and unmatched rows from either side | Review empty departments and unassigned staff together |
| CROSS | Every possible pair | Build a product-by-market planning grid |
| SELF | Rows from two aliases of one table, according to the join type I choose | Map employees to managers |

Outer joins fill columns on the missing side with `NULL`. Any join that finds multiple matches can produce multiple rows for one key. For a cross join, multiplying the row counts gives the number of pairs before filtering.

## Worked examples

The statements below are also in [examples.sql](examples.sql). I use `ORDER BY` where the result has multiple rows so it can be checked in a stable order.

### I01 · INNER JOIN

I use an inner join for order records that need a customer name. Each order matches one customer through the foreign key.

```sql
SELECT o.OrderID, c.CustomerName
FROM dbo.Orders AS o
INNER JOIN dbo.Customers AS c ON c.CustomerID = o.CustomerID
ORDER BY o.OrderID;
```

[Actual result](verified_outputs.md#i01---inner-join)

### I02 · LEFT JOIN

I keep all employees when checking department assignments. Sam stays visible with a NULL department.

```sql
SELECT e.EmployeeName, d.DepartmentName
FROM dbo.Employees AS e
LEFT JOIN dbo.Departments AS d ON d.DepartmentID = e.DepartmentID
ORDER BY e.EmployeeID;
```

[Actual result](verified_outputs.md#i02---left-join)

### I03 · RIGHT JOIN

I keep every department by putting Departments on the right. Marketing stays visible with a NULL employee. Swapping the table order gives the equivalent left join.

```sql
SELECT d.DepartmentName, e.EmployeeName
FROM dbo.Employees AS e
RIGHT JOIN dbo.Departments AS d ON d.DepartmentID = e.DepartmentID
ORDER BY d.DepartmentID, e.EmployeeID;
```

[Actual result](verified_outputs.md#i03---right-join)

### I04 · FULL OUTER JOIN

I check both sides of the staffing report at once. The result includes an empty department and an employee with no department assignment.

```sql
SELECT d.DepartmentName, e.EmployeeName
FROM dbo.Departments AS d
FULL OUTER JOIN dbo.Employees AS e ON e.DepartmentID = d.DepartmentID
ORDER BY d.DepartmentID, e.EmployeeID;
```

[Actual result](verified_outputs.md#i04---full-outer-join)

### I05 · CROSS JOIN

I build a planning grid with every combination of two departments and two products. Each side has two qualifying rows, so I expect four pairs.

```sql
SELECT d.DepartmentName, p.ProductName
FROM dbo.Departments AS d
CROSS JOIN dbo.Products AS p
WHERE d.DepartmentID <= 2 AND p.ProductID <= 2
ORDER BY d.DepartmentID, p.ProductID;
```

[Actual result](verified_outputs.md#i05---cross-join)

### I06 · SELF JOIN

I give Employees two aliases so I can read each row as an employee and look up its manager. The left join preserves employees at the top of the hierarchy.

```sql
SELECT e.EmployeeName, m.EmployeeName AS ManagerName
FROM dbo.Employees AS e
LEFT JOIN dbo.Employees AS m ON m.EmployeeID = e.ManagerID
ORDER BY e.EmployeeID;
```

[Actual result](verified_outputs.md#i06---self-join)

### I07 · Joining multiple tables

I follow the keys from customer to order to line to product. Each row represents one order line, so the customer name repeats within the order.

```sql
SELECT c.CustomerName, o.OrderID, l.LineNumber, p.ProductName
FROM dbo.Customers AS c
JOIN dbo.Orders AS o ON o.CustomerID = c.CustomerID
JOIN dbo.OrderDetails AS l ON l.OrderID = o.OrderID
JOIN dbo.Products AS p ON p.ProductID = l.ProductID
WHERE o.OrderID = 101
ORDER BY l.LineNumber;
```

[Actual result](verified_outputs.md#i07---joining-multiple-tables)

### I08 · JOIN with WHERE

I use WHERE to retain completed orders from Dublin. In an outer join, a WHERE condition on the optional table can drop NULL-extended rows. I put a match restriction in ON when I need to preserve those rows.

```sql
SELECT o.OrderID, c.CustomerName
FROM dbo.Orders AS o
JOIN dbo.Customers AS c ON c.CustomerID = o.CustomerID
WHERE o.OrderStatus = 'Completed' AND c.City = 'Dublin'
ORDER BY o.OrderID;
```

[Actual result](verified_outputs.md#i08---join-with-where)

### I09 · JOIN with GROUP BY and aggregates

I group by department ID and name to get one row per department. COUNT on the employee key gives zero for Marketing because it skips NULL.

```sql
SELECT d.DepartmentName, COUNT(e.EmployeeID) AS EmployeeCount
FROM dbo.Departments AS d
LEFT JOIN dbo.Employees AS e ON e.DepartmentID = d.DepartmentID
GROUP BY d.DepartmentID, d.DepartmentName
ORDER BY d.DepartmentID;
```

[Actual result](verified_outputs.md#i09---join-with-group-by-and-aggregates)

### I10 · Finding unmatched rows

I keep all products, then test the non-nullable line key for NULL. The Monitor Arm has never appeared on any order line.

```sql
SELECT p.ProductName
FROM dbo.Products AS p
LEFT JOIN dbo.OrderDetails AS l ON l.ProductID = p.ProductID
WHERE l.OrderID IS NULL
ORDER BY p.ProductID;
```

[Actual result](verified_outputs.md#i10---finding-unmatched-rows)

### I11 · Primary keys and foreign keys

A primary key uniquely identifies a row. A foreign key requires each non-NULL reference to identify an existing parent. Here the line key combines OrderID and LineNumber, and each line references an order and a product.

```sql
SELECT l.OrderID, l.LineNumber, p.ProductID, p.ProductName
FROM dbo.OrderDetails AS l
JOIN dbo.Products AS p ON p.ProductID = l.ProductID
WHERE l.OrderID = 102
ORDER BY l.LineNumber;
```

[Actual result](verified_outputs.md#i11---primary-keys-and-foreign-keys)

### I12 · Common mistakes and duplicate records

I compare joined rows with distinct order keys. Joining headers to lines produces one row per line and repeats multi-line orders. Joining on city or omitting part of a composite key can create extra matches. DISTINCT can hide a bad join, so I check the intended grain first.

```sql
SELECT COUNT(*) AS JoinedRows, COUNT(DISTINCT o.OrderID) AS OrdersWithLines
FROM dbo.Orders AS o
JOIN dbo.OrderDetails AS l ON l.OrderID = o.OrderID;
```

[Actual result](verified_outputs.md#i12---common-mistakes-and-duplicate-records)

## Checks I use before reporting

- I compare the row count with the distinct count of the key I intend to report. Order 101 has two lines and should count as one order.
- I check filters against a known unmatched row. Putting a completed-order filter in `WHERE` after a left join removes customers with no qualifying orders. Putting it in `ON` keeps those customers.
- I check a non-nullable key on the optional side to identify an unmatched row. Testing a nullable attribute can also flag real matches.
- I aggregate one-to-many data at the grain the metric needs. I calculate order values before averaging them, and I avoid using `SUM(DISTINCT amount)` to repair inflated totals because different orders can have equal values.
- I group by identifiers alongside labels so two customers with the same name stay separate.

## What I’m taking into Day 3

- I’ll use a scalar subquery to compare an order’s value with the overall average.
- I’ll practise `EXISTS` and `NOT EXISTS` for customer activity checks.
- I’ll write a CTE that produces one row per order, then use it to calculate average order value by city.
- I’ll reconcile a subquery and a CTE against the Day 2 results and explain which version I find easier to review.
