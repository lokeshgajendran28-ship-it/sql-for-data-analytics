USE RetailSalesTraining;
GO
SET NOCOUNT ON;

PRINT 'Example 1: SELECT and FROM';
SELECT TOP (3) SaleLineID, SaleDate, ProductName
FROM dbo.SaleLine
ORDER BY SaleLineID;

PRINT 'Example 2: SELECT DISTINCT';
SELECT DISTINCT City
FROM dbo.SaleLine
ORDER BY City;

PRINT 'Example 3: WHERE';
SELECT SaleLineID, ProductName
FROM dbo.SaleLine
WHERE City = N'Cork'
ORDER BY SaleLineID;

PRINT 'Example 4: AND, OR and NOT';
SELECT SaleLineID, City, Category
FROM dbo.SaleLine
WHERE (City = N'Dublin' OR City = N'Cork')
  AND NOT (Category = N'Accessories')
ORDER BY SaleLineID;

PRINT 'Example 5: IN, BETWEEN and LIKE';
SELECT SaleLineID, SaleDate, City, ProductName
FROM dbo.SaleLine
WHERE City IN (N'Dublin', N'Cork')
  AND SaleDate BETWEEN '20260107' AND '20260112'
  AND ProductName LIKE N'Monitor%'
ORDER BY SaleDate, SaleLineID;

PRINT 'Example 6: ORDER BY';
SELECT TOP (3) SaleLineID, ProductName,
       Quantity * UnitPriceEUR AS LineSalesEUR
FROM dbo.SaleLine
ORDER BY LineSalesEUR DESC, SaleLineID ASC;

PRINT 'Example 7: GROUP BY';
SELECT Category, COUNT(*) AS SaleLines, SUM(Quantity) AS UnitsSold
FROM dbo.SaleLine
GROUP BY Category
ORDER BY Category;

PRINT 'Example 8: SUM, COUNT, AVG, MIN and MAX';
SELECT SUM(Quantity * UnitPriceEUR) AS GrossSalesEUR,
       COUNT(*) AS SaleLines,
       AVG(CAST(Quantity AS decimal(9,2))) AS AvgUnitsPerLine,
       MIN(Quantity) AS MinUnits, MAX(Quantity) AS MaxUnits
FROM dbo.SaleLine;

PRINT 'Example 9: HAVING';
SELECT City, SUM(Quantity * UnitPriceEUR) AS GrossSalesEUR
FROM dbo.SaleLine
GROUP BY City
HAVING SUM(Quantity * UnitPriceEUR) >= 400.00
ORDER BY GrossSalesEUR DESC, City;

PRINT 'Example 10: WHERE vs HAVING';
SELECT City, SUM(Quantity * UnitPriceEUR) AS FurnitureSalesEUR
FROM dbo.SaleLine
WHERE Category = N'Furniture'
GROUP BY City
HAVING SUM(Quantity * UnitPriceEUR) >= 150.00
ORDER BY FurnitureSalesEUR DESC, City;

PRINT 'Example 11: Handling NULL values';
SELECT COUNT(*) AS OrderLines, COUNT(CustomerID) AS LinesWithCustomerID
FROM dbo.OrderPractice;

SELECT DISTINCT OrderID,
       COALESCE(CAST(CustomerID AS nvarchar(12)), N'Unidentified') AS Customer
FROM dbo.OrderPractice
WHERE CustomerID IS NULL
ORDER BY OrderID;
