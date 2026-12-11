# Mini case study · Retail Sales Performance Analysis

**All records are fictional practice data.** They do not represent a company, a client or confidential work.

## Business problem

A retail manager wants a short sales snapshot covering 3–12 January 2026. The report should show gross sales, compare the cities and product categories, and flag which products warrant a closer look.

## Objectives

- Check the sale-line grain, coverage, unique IDs and basic quantity and price rules.
- Calculate gross sales, units sold and the number of sale lines.
- Rank cities, categories and products by gross sales and compare revenue with units.

Run [setup.sql](setup.sql), select `RetailSalesTraining` in SSMS, then execute the queries in order. Gross sales are quantity × unit price. Each row is a sale line.

## 1. Validate the input

```sql
SELECT COUNT(*) AS SaleLines,
       COUNT(DISTINCT SaleLineID) AS DistinctLineIDs,
       COUNT(DISTINCT City) AS Cities,
       MIN(SaleDate) AS FirstSale, MAX(SaleDate) AS LastSale,
       SUM(CASE WHEN Quantity <= 0 OR UnitPriceEUR < 0 THEN 1 ELSE 0 END) AS InvalidLines
FROM dbo.SaleLine;
```

**Output**

12 lines; 12 distinct IDs; 4 cities; 2026-01-03 to 2026-01-12; 0 invalid quantity/price lines.

## 2. Calculate headline performance

```sql
SELECT SUM(Quantity * UnitPriceEUR) AS GrossSalesEUR,
       SUM(Quantity) AS UnitsSold,
       COUNT(*) AS SaleLines
FROM dbo.SaleLine;
```

**Output**

€1,997.10 gross sales, 26 units, 12 sale lines.

## 3. Compare categories

```sql
SELECT Category, SUM(Quantity) AS UnitsSold,
       SUM(Quantity * UnitPriceEUR) AS GrossSalesEUR
FROM dbo.SaleLine
GROUP BY Category
ORDER BY GrossSalesEUR DESC, Category;
```

**Output**

| Category | Units | Gross sales |
| --- | ---: | ---: |
| Furniture | 10 | €790.30 |
| Displays | 4 | €776.00 |
| Accessories | 12 | €430.80 |

## 4. Compare cities

```sql
SELECT City, COUNT(*) AS SaleLines,
       SUM(Quantity * UnitPriceEUR) AS GrossSalesEUR
FROM dbo.SaleLine
GROUP BY City
ORDER BY GrossSalesEUR DESC, City;
```

**Output**

| City | Lines | Gross sales |
| --- | ---: | ---: |
| Cork | 3 | €915.00 |
| Galway | 3 | €400.50 |
| Dublin | 4 | €393.00 |
| Limerick | 2 | €288.60 |

## 5. Rank products by revenue

```sql
SELECT TOP (3) ProductName, SUM(Quantity) AS UnitsSold,
       SUM(Quantity * UnitPriceEUR) AS GrossSalesEUR
FROM dbo.SaleLine
GROUP BY ProductName
ORDER BY GrossSalesEUR DESC, ProductName;
```

**Output**

| Product | Units | Gross sales |
| --- | ---: | ---: |
| Office Chair | 3 | €567.00 |
| Monitor 27-inch | 2 | €458.00 |
| Monitor 24-inch | 2 | €318.00 |

## Findings and recommendations

- Cork led at **€915.00**, about **45.8%** of gross sales. Compare its sales mix with other cities over several complete periods before setting location targets.
- Furniture led revenue at **€790.30**. Accessories led units at **12**, so the top category depends on the measure. Review units, selling price and margin separately before changing assortment or inventory.
- Office Chair had the highest product revenue at **€567.00**. Track whether demand persists and compare margins and stock availability before increasing stock.

## Limitations

This is a small fictional sample covering ten calendar days. There are no returns, costs, discounts, order IDs or customer IDs in the main table. Gross sales cannot establish profitability, repeat buying, average order value or long-term trends. The separate `dbo.OrderPractice` fixture supports independent customer and order exercises and should not be combined with the main sales totals.

## Interview explanation

> I built a short sales snapshot from fictional retail data. I checked the dates and IDs, calculated line revenue, then grouped the results by city, category and product. Cork had the highest sales, while Furniture led revenue and Accessories led units. I would check more periods and margin data before recommending a stock change.
