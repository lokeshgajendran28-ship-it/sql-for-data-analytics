USE RetailSalesTraining;
GO
SET NOCOUNT ON;

-- 1. Return the sale line ID, date and product from dbo.SaleLine. Sort by line ID.
PRINT 'Exercise 1';
SELECT SaleLineID, SaleDate, ProductName
FROM dbo.SaleLine
ORDER BY SaleLineID;

-- 2. List the distinct categories in alphabetical order.
PRINT 'Exercise 2';
SELECT DISTINCT Category
FROM dbo.SaleLine
ORDER BY Category;

-- 3. Show the line ID, product and quantity for sales in Cork.
PRINT 'Exercise 3';
SELECT SaleLineID, ProductName, Quantity
FROM dbo.SaleLine
WHERE City = N'Cork'
ORDER BY SaleLineID;

-- 4. Find sales dated 7 to 10 January 2026 inclusive. Sort by date and line ID.
PRINT 'Exercise 4';
SELECT SaleLineID, SaleDate, ProductName
FROM dbo.SaleLine
WHERE SaleDate BETWEEN '20260107' AND '20260110'
ORDER BY SaleDate, SaleLineID;

-- 5. Find product names starting with Monitor and sort them by unit price, highest first. Break ties by line ID.
PRINT 'Exercise 5';
SELECT SaleLineID, ProductName, UnitPriceEUR
FROM dbo.SaleLine
WHERE ProductName LIKE N'Monitor%'
ORDER BY UnitPriceEUR DESC, SaleLineID;

-- 6. Find Dublin or Galway sale lines outside Furniture with at least two units.
PRINT 'Exercise 6';
SELECT SaleLineID, City, ProductName, Quantity
FROM dbo.SaleLine
WHERE City IN (N'Dublin', N'Galway') AND NOT (Category = N'Furniture') AND Quantity >= 2
ORDER BY SaleLineID;

-- 7. Report sale lines and units sold by category. Sort by total units from highest to lowest.
PRINT 'Exercise 7';
SELECT Category, COUNT(*) AS SaleLines, SUM(Quantity) AS UnitsSold
FROM dbo.SaleLine
GROUP BY Category
ORDER BY UnitsSold DESC, Category;

-- 8. Find cities with at least four accessory units. Filter to Accessories before grouping.
PRINT 'Exercise 8';
SELECT City, SUM(Quantity) AS AccessoryUnits
FROM dbo.SaleLine
WHERE Category = N'Accessories'
GROUP BY City
HAVING SUM(Quantity) >= 4
ORDER BY AccessoryUnits DESC, City;

-- 9. Find the lowest, highest and average unit price among Displays lines. Report the average to two decimals. Give each line equal weight.
PRINT 'Exercise 9';
SELECT MIN(UnitPriceEUR) AS MinPrice, MAX(UnitPriceEUR) AS MaxPrice, CAST(AVG(UnitPriceEUR) AS decimal(9,2)) AS AvgLinePrice
FROM dbo.SaleLine
WHERE Category = N'Displays';

-- 10. From dbo.OrderPractice, count all lines and lines with a known customer ID. Find the missing count from their difference.
PRINT 'Exercise 10';
SELECT COUNT(*) AS AllLines, COUNT(CustomerID) AS KnownCustomerLines, COUNT(*) - COUNT(CustomerID) AS MissingCustomerLines
FROM dbo.OrderPractice;

-- 11. Total revenue. Calculate overall gross sales in euro and total units from dbo.SaleLine. Use quantity × unit price for each line.
PRINT 'Exercise 11';
SELECT SUM(Quantity * UnitPriceEUR) AS GrossSalesEUR, SUM(Quantity) AS UnitsSold
FROM dbo.SaleLine;

-- 12. Product performance. Rank the three products with the highest gross sales in dbo.SaleLine. Include units sold and break revenue ties by product name.
PRINT 'Exercise 12';
SELECT TOP (3) ProductName, SUM(Quantity) AS UnitsSold, SUM(Quantity * UnitPriceEUR) AS GrossSalesEUR
FROM dbo.SaleLine
GROUP BY ProductName
ORDER BY GrossSalesEUR DESC, ProductName;

-- 13. Regional sales. Treat city as a location grouping. Report gross sales and sale lines for cities with at least €400 in sales.
PRINT 'Exercise 13';
SELECT City, SUM(Quantity * UnitPriceEUR) AS GrossSalesEUR, COUNT(*) AS SaleLines
FROM dbo.SaleLine
GROUP BY City
HAVING SUM(Quantity * UnitPriceEUR) >= 400.00
ORDER BY GrossSalesEUR DESC, City;

-- 14. Customer purchasing behaviour. Use dbo.OrderPractice to identify known customers who placed at least two distinct orders. Show customer ID, order count and gross sales. Exclude missing customer IDs.
PRINT 'Exercise 14';
SELECT CustomerID, COUNT(DISTINCT OrderID) AS Orders, SUM(Quantity * UnitPriceEUR) AS GrossSalesEUR
FROM dbo.OrderPractice
WHERE CustomerID IS NOT NULL
GROUP BY CustomerID
HAVING COUNT(DISTINCT OrderID) >= 2
ORDER BY Orders DESC, CustomerID;

-- 15. Average order value. Calculate total sales, distinct orders and average order value in dbo.OrderPractice. Include the unidentified order. Use NULLIF on the denominator so an empty result never divides by zero.
PRINT 'Exercise 15';
SELECT SUM(Quantity * UnitPriceEUR) AS GrossSalesEUR, COUNT(DISTINCT OrderID) AS Orders,
       CAST(SUM(Quantity * UnitPriceEUR) / NULLIF(COUNT(DISTINCT OrderID), 0) AS decimal(12,2)) AS AvgOrderValueEUR
FROM dbo.OrderPractice;
