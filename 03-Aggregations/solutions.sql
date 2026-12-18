-- P01
-- Count headers to avoid counting lines as orders.
SELECT COUNT(*) AS TotalOrders FROM #orders;
GO
-- P02
-- COUNT of a nullable column skips missing values.
SELECT COUNT(CustomerID) AS IdentifiedOrders FROM #orders;
GO
-- P03
-- Distinct counting ignores repeated customer IDs and NULL.
SELECT COUNT(DISTINCT CustomerID) AS KnownCustomers FROM #orders;
GO
-- P04
-- Use the cleaned line table after replay removal.
SELECT COUNT(*) AS Lines FROM #sales;
GO
-- P05
-- Filter to the order before summing quantities.
SELECT SUM(Qty) AS Units FROM #sales WHERE OrderID = 101;
GO
-- P06
-- Average line amounts only when the question specifies line value.
SELECT CAST(AVG(Net) AS decimal(12,2)) AS MeanLineNet FROM #sales WHERE OrderID = 101;
GO
-- P07
-- Use both endpoints to describe the range.
SELECT MIN(Qty) AS MinQty, MAX(Qty) AS MaxQty FROM #sales;
GO
-- P08
-- Group by status and count the header rows.
SELECT Status, COUNT(*) AS Orders FROM #facts GROUP BY Status ORDER BY Status;
GO
-- P09
-- IS NULL tests for an absent discount.
SELECT COUNT(*) AS MissingDiscounts FROM #sales WHERE Discount IS NULL;
GO
-- P10
-- The half-open range includes all of January.
SELECT COUNT(*) AS JanuaryOrders FROM #orders WHERE OrderDate >= '20260101' AND OrderDate < '20260201';
GO
-- P11
-- Both grouping columns determine the output grain. SQL groups unknown regions together.
SELECT Region, Status, COUNT(*) AS Orders FROM #facts GROUP BY Region, Status ORDER BY Region, Status;
GO
-- P12
-- Apply the threshold after the status groups are counted.
SELECT Status, COUNT(*) AS Orders FROM #facts GROUP BY Status HAVING COUNT(*) >= 3 ORDER BY Status;
GO
-- P13
-- Filter eligible rows in WHERE and apply the target in HAVING.
SELECT Region, SUM(OrderNet) AS Revenue FROM #facts WHERE Status = 'Completed' GROUP BY Region HAVING SUM(OrderNet) > 300 ORDER BY Region;
GO
-- P14
-- Define the label once and count it. The eligibility condition keeps unknown values out of the Standard bucket.
WITH Bucketed AS (SELECT CASE WHEN OrderNet >= 100 THEN 'High' ELSE 'Standard' END AS Bucket FROM #facts WHERE Status = 'Completed' AND OrderNet IS NOT NULL) SELECT Bucket, COUNT(*) AS Orders FROM Bucketed GROUP BY Bucket ORDER BY Bucket;
GO
-- P15
-- The implicit ELSE NULL makes each COUNT pick up only its own status.
SELECT COUNT(CASE WHEN Status = 'Pending' THEN 1 END) AS Pending, COUNT(CASE WHEN Status = 'Cancelled' THEN 1 END) AS Cancelled FROM #facts;
GO
-- P16
-- The first denominator counts supplied values. The second counts every line.
SELECT CAST(AVG(Discount) AS decimal(12,2)) AS SuppliedAverage, CAST(AVG(COALESCE(Discount, 0)) AS decimal(12,2)) AS AllLinesAverage FROM #sales;
GO
-- P17
-- Month and region together define each result row.
SELECT MonthStart, Region, COUNT(*) AS Orders, SUM(OrderNet) AS Revenue FROM #facts WHERE Status = 'Completed' GROUP BY MonthStart, Region ORDER BY MonthStart, Region;
GO
-- P18
-- ROLLUP follows the column hierarchy. The flags identify subtotal rows.
SELECT MonthStart, Status, GROUPING(MonthStart) AS AllMonths, GROUPING(Status) AS AllStatuses, COUNT(*) AS Orders FROM #facts GROUP BY ROLLUP(MonthStart, Status) ORDER BY GROUPING(MonthStart), MonthStart, GROUPING(Status), Status;
GO
-- P19
-- GROUPING SETS skips customer-region intersections. Grouping flags distinguish missing detail values from rollup values.
SELECT CustomerID, Region, GROUPING(CustomerID) AS AllCustomers, GROUPING(Region) AS AllRegions, SUM(OrderNet) AS Revenue FROM #facts WHERE Status = 'Completed' GROUP BY GROUPING SETS ((CustomerID), (Region), ()) ORDER BY GROUPING(CustomerID), GROUPING(Region), CustomerID, Region;
GO
-- P20
-- Group by the source line key. Equal amounts on different line IDs are valid.
SELECT LineID, COUNT(*) - 1 AS ExcessCopies FROM #raw GROUP BY LineID HAVING COUNT(*) > 1 ORDER BY LineID;
GO
-- P21
-- Start from the calendar and count header IDs. A zero denominator returns NULL AOV.
SELECT m.MonthStart, COUNT(f.OrderID) AS TotalOrders,
       COUNT(CASE WHEN f.Status = 'Completed' THEN 1 END) AS CompletedOrders,
       CAST(COALESCE(SUM(CASE WHEN f.Status = 'Completed' THEN f.OrderNet END), 0) AS decimal(14,2)) AS Revenue,
       CAST(SUM(CASE WHEN f.Status = 'Completed' THEN f.OrderNet END) /
            NULLIF(COUNT(CASE WHEN f.Status = 'Completed' THEN 1 END), 0) AS decimal(14,2)) AS AOV
FROM #months AS m
LEFT JOIN #facts AS f ON f.MonthStart = m.MonthStart
GROUP BY m.MonthStart ORDER BY m.MonthStart;
GO
-- P22
-- Use completed canonical lines because a single order may contain several categories.
SELECT s.Category, SUM(s.Net) AS Revenue
FROM #sales AS s JOIN #facts AS f ON f.OrderID = s.OrderID
WHERE f.Status = 'Completed'
GROUP BY s.Category ORDER BY Revenue DESC, s.Category;
GO
-- P23
-- Rank products by revenue and use product name as a deterministic secondary sort.
SELECT TOP (2) s.ProductName, SUM(s.Qty) AS Units, SUM(s.Net) AS Revenue
FROM #sales AS s JOIN #facts AS f ON f.OrderID = s.OrderID
WHERE f.Status = 'Completed'
GROUP BY s.ProductName ORDER BY Revenue DESC, s.ProductName;
GO
-- P24
-- Order-level totals avoid counting a customer order more than once.
SELECT CustomerID, COUNT(*) AS Orders, SUM(OrderNet) AS Spend FROM #facts WHERE Status = 'Completed' AND CustomerID IS NOT NULL GROUP BY CustomerID ORDER BY Spend DESC, CustomerID;
GO
-- P25
-- Retain the unknown bucket so the regional report reconciles to the total.
SELECT COALESCE(Region, 'Unknown') AS RegionLabel, COUNT(*) AS Orders, SUM(OrderNet) AS Revenue
FROM #facts WHERE Status = 'Completed'
GROUP BY Region ORDER BY Revenue DESC, Region;
GO
-- P26
-- Use the previous calendar row for the baseline and guard against division by zero.
WITH Monthly AS (
    SELECT m.MonthStart, COUNT(f.OrderID) AS TotalOrders,
       COUNT(CASE WHEN f.Status = 'Completed' THEN 1 END) AS CompletedOrders,
       CAST(COALESCE(SUM(CASE WHEN f.Status = 'Completed' THEN f.OrderNet END), 0) AS decimal(14,2)) AS Revenue,
       CAST(SUM(CASE WHEN f.Status = 'Completed' THEN f.OrderNet END) /
            NULLIF(COUNT(CASE WHEN f.Status = 'Completed' THEN 1 END), 0) AS decimal(14,2)) AS AOV
FROM #months AS m
LEFT JOIN #facts AS f ON f.MonthStart = m.MonthStart
GROUP BY m.MonthStart
), Previous AS (
    SELECT MonthStart, Revenue, LAG(Revenue) OVER (ORDER BY MonthStart) AS PreviousRevenue
    FROM Monthly
)
SELECT MonthStart, Revenue, PreviousRevenue,
       CAST(100.0 * (Revenue - PreviousRevenue) / NULLIF(PreviousRevenue, 0) AS decimal(10,2)) AS GrowthPct
FROM Previous ORDER BY MonthStart;
GO
-- P27
-- Report detail coverage alongside totals. Pending and cancelled values stay separate from recognised revenue.
SELECT Status, COUNT(*) AS Orders, COUNT(OrderNet) AS OrdersWithDetail, SUM(OrderNet) AS KnownValue FROM #facts GROUP BY Status ORDER BY Status;
GO
-- P28
-- Zero joined line IDs means there is no reported detail.
SELECT OrderID, Status FROM #facts WHERE LineCount = 0 ORDER BY OrderID;
GO
-- P29
-- Aggregate separately at each grain before comparing totals.
WITH Totals AS (SELECT (SELECT SUM(s.Net) FROM #sales AS s JOIN #orders AS o ON o.OrderID = s.OrderID WHERE o.Status = 'Completed') AS LineRevenue, (SELECT SUM(OrderNet) FROM #facts WHERE Status = 'Completed') AS HeaderRevenue) SELECT LineRevenue, HeaderRevenue, LineRevenue - HeaderRevenue AS Difference FROM Totals;
GO
-- P30
-- Divide the unknown-customer revenue by all recognised revenue, including the unknown bucket.
SELECT SUM(CASE WHEN CustomerID IS NULL THEN OrderNet ELSE 0 END) AS UnknownRevenue, CAST(100.0 * SUM(CASE WHEN CustomerID IS NULL THEN OrderNet ELSE 0 END) / NULLIF(SUM(OrderNet), 0) AS decimal(10,2)) AS UnknownPct FROM #facts WHERE Status = 'Completed';
