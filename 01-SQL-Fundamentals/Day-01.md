# Day 1 · SQL fundamentals

**11 December 2026** · SQL Server · Fictional retail data

Start with [setup.sql](setup.sql), which uses `RetailSalesTraining`. The main table, `dbo.SaleLine`, has 12 sale lines across four Irish cities. A line is a product and quantity at a unit price. Line revenue is `Quantity * UnitPriceEUR`. A sale line alone does not identify a customer or an order. `dbo.OrderPractice` is a separate fictional fixture for exercises that require those identifiers.

For a refresher on `CREATE TABLE` and `INSERT`, open the setup script. `CREATE TABLE` defines the columns and their rules, and `INSERT` adds the rows. The seed includes a positive-quantity check and a fixed-precision euro price. A fresh setup yields 12 sale lines and eight separate order practice lines. Existing tables are preserved on rerun.

The queries below are also in [examples.sql](examples.sql).

## 1. SELECT and FROM

`SELECT` chooses the columns or calculations you want. `FROM` says which table supplies the rows.

**Syntax**

```sql
SELECT column1, column2 FROM schema_name.table_name;
```

**Business example** · Show three sale lines when checking whether the import has the expected columns.

```sql
SELECT TOP (3) SaleLineID, SaleDate, ProductName
FROM dbo.SaleLine
ORDER BY SaleLineID;
```

**Expected output**

| SaleLineID | SaleDate | ProductName |
| ---: | --- | --- |
| 1 | 2026-01-03 | Wireless Mouse |
| 2 | 2026-01-04 | USB-C Hub |
| 3 | 2026-01-05 | Monitor 24-inch |

**Common mistake** · Using `SELECT *` in a report that needs only a few columns. Using `TOP` without `ORDER BY` when the selected rows matter.

**Interview question** · What is the difference between SELECT and FROM?

**Spoken answer** · SELECT tells SQL which values to show. FROM tells it where to get the data. In a sales report, I might select the sale date and product from the sale-line table. That keeps the result focused on what the reader needs.

## 2. SELECT DISTINCT

`DISTINCT` removes repeated combinations of the selected columns.

**Syntax**

```sql
SELECT DISTINCT column1, column2 FROM schema_name.table_name;
```

**Business example** · List cities with at least one recorded sale.

```sql
SELECT DISTINCT City
FROM dbo.SaleLine
ORDER BY City;
```

**Expected output**

City: Cork, Dublin, Galway, Limerick.

**Common mistake** · Adding `ProductName` changes the grain to city–product pairs. Using `DISTINCT` to hide unexpected duplicate rows without checking their cause.

**Interview question** · Does DISTINCT apply to only the first selected column?

**Spoken answer** · It applies to the whole selected row. If I select city and category, I get each city and category pair once. I use it for lists of unique values, and I check whether repeated data is expected before relying on it.

## 3. WHERE

`WHERE` keeps individual rows that meet a condition.

**Syntax**

```sql
SELECT columns FROM schema_name.table_name WHERE condition;
```

**Business example** · Find sale lines for a Cork store-area review.

```sql
SELECT SaleLineID, ProductName
FROM dbo.SaleLine
WHERE City = N'Cork'
ORDER BY SaleLineID;
```

**Expected output**

2 USB-C Hub, 7 Monitor 27-inch, 11 Office Chair.

**Common mistake** · Omitting quotes around text or putting an aggregate such as `SUM(Quantity)` in `WHERE`.

**Interview question** · When do you use WHERE?

**Spoken answer** · I use WHERE to choose which rows feed the result. For example, I can keep Cork sale lines before calculating any totals. It makes the scope of the report clear and prevents unrelated rows from affecting the numbers.

## 4. AND, OR and NOT

`AND` requires both conditions. `OR` accepts either. `NOT` reverses a condition for true or false results. An unknown comparison involving `NULL` remains unknown when negated.

**Syntax**

```sql
WHERE (condition1 OR condition2) AND NOT (condition3)
```

**Business example** · Review Dublin and Cork sales outside Accessories.

```sql
SELECT SaleLineID, City, Category
FROM dbo.SaleLine
WHERE (City = N'Dublin' OR City = N'Cork')
  AND NOT (Category = N'Accessories')
ORDER BY SaleLineID;
```

**Expected output**

3 Dublin / Displays, 6 Dublin / Furniture, 7 Cork / Displays, 11 Cork / Furniture.

**Common mistake** · Leaving out parentheses when mixing `AND` and `OR`. SQL evaluates `AND` before `OR`.

**Interview question** · Why do parentheses matter with AND and OR?

**Spoken answer** · Parentheses make the intended grouping clear. If I want Dublin or Cork and also want to exclude Accessories, I group the cities first. Otherwise, SQL may apply the category condition to only one city and return rows I didn’t intend to include.

## 5. IN, BETWEEN and LIKE

`IN` checks membership in a list. `BETWEEN` includes both endpoints. `LIKE` matches text patterns, where `%` means zero or more characters and `_` means one character.

**Syntax**

```sql
WHERE column1 IN (value1, value2) AND column2 BETWEEN low AND high AND column3 LIKE pattern
```

**Business example** · Find monitor sales in Cork or Dublin from 7 to 12 January 2026.

```sql
SELECT SaleLineID, SaleDate, City, ProductName
FROM dbo.SaleLine
WHERE City IN (N'Dublin', N'Cork')
  AND SaleDate BETWEEN '20260107' AND '20260112'
  AND ProductName LIKE N'Monitor%'
ORDER BY SaleDate, SaleLineID;
```

**Expected output**

7 | 2026-01-08 | Cork | Monitor 27-inch.

**Common mistake** · Assuming `BETWEEN` excludes endpoints. For timestamp columns, an inclusive end date written at midnight can miss the rest of that day. Use an exclusive next-day upper bound when filtering whole days.

**Interview question** · When would you use IN or LIKE?

**Spoken answer** · I use IN when I know the exact allowed values, such as Cork or Dublin. I use LIKE when I need a pattern, such as product names starting with Monitor. BETWEEN is useful for a range when including both endpoints is what I want.

## 6. ORDER BY

`ORDER BY` controls the display order. `ASC` sorts ascending and `DESC` descending.

**Syntax**

```sql
SELECT columns FROM schema_name.table_name ORDER BY expression DESC, tie_breaker ASC;
```

**Business example** · Show the three highest-valued sale lines.

```sql
SELECT TOP (3) SaleLineID, ProductName,
       Quantity * UnitPriceEUR AS LineSalesEUR
FROM dbo.SaleLine
ORDER BY LineSalesEUR DESC, SaleLineID ASC;
```

**Expected output**

7 Monitor 27-inch €458.00, 11 Office Chair €378.00, 5 Office Chair €189.00.

**Common mistake** · Assuming SQL Server returns rows in insertion order. Using `TOP` with an order that leaves ties unresolved.

**Interview question** · How do you make a top-three result repeatable?

**Spoken answer** · I sort by the measure in descending order and add a unique ID to break ties. Then TOP three returns the same rows for the same data. That matters when a recruiter asks why two rows with the same value might swap places.

## 7. GROUP BY

`GROUP BY` puts matching rows together and returns one result per group. An aggregate calculates a value for that group.

**Syntax**

```sql
SELECT grouping_column, SUM(measure) AS Total FROM schema_name.table_name GROUP BY grouping_column;
```

**Business example** · Build a category report with line count and units sold.

```sql
SELECT Category, COUNT(*) AS SaleLines, SUM(Quantity) AS UnitsSold
FROM dbo.SaleLine
GROUP BY Category
ORDER BY Category;
```

**Expected output**

| Category | SaleLines | UnitsSold |
| --- | ---: | ---: |
| Accessories | 5 | 12 |
| Displays | 3 | 4 |
| Furniture | 4 | 10 |

**Common mistake** · Selecting `ProductName` when grouping only by category. Confusing `COUNT(*)`, which counts rows, with `SUM(Quantity)`, which counts units.

**Interview question** · What does GROUP BY do?

**Spoken answer** · It gives me one summary row for each group I choose. If I group by category, I can show the units sold per category instead of every sale line. I start by deciding what one row in the report should represent.

## 8. SUM, COUNT, AVG, MIN and MAX

`SUM` adds values, `COUNT` counts rows or known values, `AVG` calculates a mean, and `MIN` and `MAX` find extremes.

**Syntax**

```sql
SELECT SUM(expression), COUNT(*), AVG(expression), MIN(expression), MAX(expression) FROM schema_name.table_name;
```

**Business example** · Summarise the size and value of the retail sample.

```sql
SELECT SUM(Quantity * UnitPriceEUR) AS GrossSalesEUR,
       COUNT(*) AS SaleLines,
       AVG(CAST(Quantity AS decimal(9,2))) AS AvgUnitsPerLine,
       MIN(Quantity) AS MinUnits, MAX(Quantity) AS MaxUnits
FROM dbo.SaleLine;
```

**Expected output**

GrossSalesEUR 1997.10 | SaleLines 12 | AvgUnitsPerLine 2.166666 | MinUnits 1 | MaxUnits 4.

**Common mistake** · Averaging an integer in SQL Server and expecting decimals. Counting rows when the business metric is units sold or distinct orders.

**Interview question** · How do COUNT(*) and COUNT(column) differ?

**Spoken answer** · COUNT star counts every row. COUNT of a column counts only rows with a known value in that column. I use the first for total activity and the second when I want to know, for example, how many lines have a customer ID recorded.

## 9. HAVING

`HAVING` keeps or removes groups after SQL calculates their aggregates.

**Syntax**

```sql
SELECT grouping_column, SUM(measure) FROM schema_name.table_name GROUP BY grouping_column HAVING SUM(measure) >= threshold;
```

**Business example** · Show cities that reached at least €400 in gross sales.

```sql
SELECT City, SUM(Quantity * UnitPriceEUR) AS GrossSalesEUR
FROM dbo.SaleLine
GROUP BY City
HAVING SUM(Quantity * UnitPriceEUR) >= 400.00
ORDER BY GrossSalesEUR DESC, City;
```

**Expected output**

Cork €915.00; Galway €400.50.

**Common mistake** · Using `WHERE SUM(...)`; using a `SELECT` alias in `HAVING` in SQL Server. Repeat the aggregate or use an outer query.

**Interview question** · When would you use HAVING?

**Spoken answer** · I use HAVING when the condition depends on a group total. For example, I group sales by city and keep only cities with at least four hundred euro in sales. Each city is checked after its total is calculated.

## 10. WHERE vs HAVING

`WHERE` selects the input rows. `HAVING` tests the grouped result.

**Syntax**

```sql
SELECT grouping_column, SUM(measure) FROM schema_name.table_name WHERE row_condition GROUP BY grouping_column HAVING SUM(measure) >= threshold;
```

**Business example** · Find cities with at least €150 in furniture sales.

```sql
SELECT City, SUM(Quantity * UnitPriceEUR) AS FurnitureSalesEUR
FROM dbo.SaleLine
WHERE Category = N'Furniture'
GROUP BY City
HAVING SUM(Quantity * UnitPriceEUR) >= 150.00
ORDER BY FurnitureSalesEUR DESC, City;
```

**Expected output**

Cork €378.00; Limerick €189.00.

**Common mistake** · Filtering on individual line value before summing when the threshold actually applies to the whole city total.

**Interview question** · Can WHERE and HAVING appear in the same query?

**Spoken answer** · Yes. WHERE decides which individual records go into the calculation. HAVING decides which groups to keep afterwards. For furniture sales, I use WHERE for the furniture category and HAVING to test each city’s total furniture sales.

## 11. Handling NULL values

`NULL` means a value is missing or unknown. Test it with `IS NULL`, or display a replacement with `COALESCE`. Most aggregates ignore `NULL`.

**Syntax**

```sql
WHERE column IS NULL;  -- Display a fallback: COALESCE(column, replacement)
```

**Business example** · Check how many order lines have a customer ID and identify the unassigned order.

```sql
SELECT COUNT(*) AS OrderLines, COUNT(CustomerID) AS LinesWithCustomerID
FROM dbo.OrderPractice;

SELECT DISTINCT OrderID,
       COALESCE(CAST(CustomerID AS nvarchar(12)), N'Unidentified') AS Customer
FROM dbo.OrderPractice
WHERE CustomerID IS NULL
ORDER BY OrderID;
```

**Expected output**

First result: 8 order lines, 7 with a customer ID. Second result: order 1004, Unidentified.

**Common mistake** · Using `= NULL` or assuming a missing value means zero. `COUNT(CustomerID)` counts known IDs per row, so repeat customers can appear more than once.

**Interview question** · How do you check for a missing value in SQL Server?

**Spoken answer** · I use IS NULL because an ordinary equality comparison can’t say whether a missing value is equal to something. In a retail report I might label it Unidentified for display, while keeping the original missing value for data-quality checks.

Continue with the [15 practice questions](practice_questions.md).
