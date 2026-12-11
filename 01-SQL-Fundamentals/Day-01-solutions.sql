USE RetailSalesTraining;
GO

-- 1. Use a temporary table so the training data stays unchanged.
DROP TABLE IF EXISTS #PracticeSale;
CREATE TABLE #PracticeSale (
    ProductName nvarchar(80) NOT NULL,
    Quantity smallint NOT NULL CHECK (Quantity > 0),
    UnitPriceEUR decimal(9,2) NOT NULL CHECK (UnitPriceEUR >= 0)
);
INSERT INTO #PracticeSale (ProductName, Quantity, UnitPriceEUR)
VALUES (N'Wireless Mouse', 2, 24.90), (N'USB-C Hub', 1, 39.50);

SELECT ProductName, Quantity, UnitPriceEUR,
       Quantity * UnitPriceEUR AS LineSalesEUR
FROM #PracticeSale
ORDER BY ProductName;

-- 2. Compare the date column with an unambiguous date literal.
SELECT SaleLineID, SaleDate, ProductName, Quantity
FROM dbo.SaleLine
WHERE City = N'Dublin'
  AND SaleDate >= '20260107'
ORDER BY SaleDate, SaleLineID;

-- 3. Use the SELECT alias in ORDER BY.
SELECT SaleLineID, ProductName, Quantity * UnitPriceEUR AS LineSalesEUR
FROM dbo.SaleLine
WHERE Category = N'Displays'
ORDER BY LineSalesEUR DESC, SaleLineID;

-- 4. Count rows for sale lines, and sum quantities for units.
SELECT Category, COUNT(*) AS SaleLines, SUM(Quantity) AS UnitsSold,
       SUM(Quantity * UnitPriceEUR) AS GrossSalesEUR
FROM dbo.SaleLine
GROUP BY Category
ORDER BY GrossSalesEUR DESC, Category;

-- 5. HAVING tests the sum after grouping by city.
SELECT City, SUM(Quantity * UnitPriceEUR) AS GrossSalesEUR
FROM dbo.SaleLine
GROUP BY City
HAVING SUM(Quantity * UnitPriceEUR) >= 300.00
ORDER BY GrossSalesEUR DESC, City;

-- 6. WHERE excludes non-accessory rows before calculating each city total.
SELECT City, SUM(Quantity) AS AccessoryUnits
FROM dbo.SaleLine
WHERE Category = N'Accessories'
GROUP BY City
HAVING SUM(Quantity) >= 4
ORDER BY AccessoryUnits DESC, City;
