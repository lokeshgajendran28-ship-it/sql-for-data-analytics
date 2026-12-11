USE RetailSalesTraining;
GO

-- SELECT: show the product, its quantity and the value of each sale line.
SELECT SaleLineID, ProductName, Quantity, UnitPriceEUR,
       Quantity * UnitPriceEUR AS LineSalesEUR
FROM dbo.SaleLine
ORDER BY SaleLineID;

-- WHERE and ORDER BY: find Cork sales, highest line value first.
SELECT SaleLineID, ProductName, Quantity * UnitPriceEUR AS LineSalesEUR
FROM dbo.SaleLine
WHERE City = N'Cork'
ORDER BY LineSalesEUR DESC, SaleLineID ASC;

-- GROUP BY: calculate one set of totals for each category.
SELECT Category, COUNT(*) AS SaleLines, SUM(Quantity) AS UnitsSold,
       SUM(Quantity * UnitPriceEUR) AS GrossSalesEUR
FROM dbo.SaleLine
GROUP BY Category
ORDER BY GrossSalesEUR DESC, Category ASC;

-- WHERE filters rows first. HAVING filters the resulting groups.
SELECT City, SUM(Quantity) AS FurnitureUnits
FROM dbo.SaleLine
WHERE Category = N'Furniture'
GROUP BY City
HAVING SUM(Quantity) >= 3
ORDER BY FurnitureUnits DESC, City ASC;
