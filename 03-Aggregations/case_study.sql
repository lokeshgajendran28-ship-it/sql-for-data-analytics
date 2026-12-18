-- C01 - Monthly scorecard
SELECT m.MonthStart, COUNT(f.OrderID) AS TotalOrders,
       COUNT(CASE WHEN f.Status = 'Completed' THEN 1 END) AS CompletedOrders,
       CAST(COALESCE(SUM(CASE WHEN f.Status = 'Completed' THEN f.OrderNet END), 0) AS decimal(14,2)) AS Revenue,
       CAST(SUM(CASE WHEN f.Status = 'Completed' THEN f.OrderNet END) /
            NULLIF(COUNT(CASE WHEN f.Status = 'Completed' THEN 1 END), 0) AS decimal(14,2)) AS AOV
FROM #months AS m
LEFT JOIN #facts AS f ON f.MonthStart = m.MonthStart
GROUP BY m.MonthStart ORDER BY m.MonthStart;
GO
-- C02 - Category sales
SELECT s.Category, SUM(s.Net) AS Revenue
FROM #sales AS s JOIN #facts AS f ON f.OrderID = s.OrderID
WHERE f.Status = 'Completed'
GROUP BY s.Category ORDER BY Revenue DESC, s.Category;
GO
-- C03 - Product performance
SELECT s.ProductName, SUM(s.Qty) AS Units, SUM(s.Net) AS Revenue
FROM #sales AS s JOIN #facts AS f ON f.OrderID = s.OrderID
WHERE f.Status = 'Completed'
GROUP BY s.ProductName ORDER BY Revenue DESC, s.ProductName;
GO
-- C04 - Customer spending
SELECT CustomerID, COUNT(*) AS Orders, SUM(OrderNet) AS Revenue
FROM #facts WHERE Status = 'Completed'
GROUP BY CustomerID ORDER BY Revenue DESC, CustomerID;
GO
-- C05 - Regional performance
SELECT COALESCE(Region, 'Unknown') AS RegionLabel, COUNT(*) AS Orders, SUM(OrderNet) AS Revenue
FROM #facts WHERE Status = 'Completed'
GROUP BY Region ORDER BY Revenue DESC, Region;
GO
-- C06 - Monthly growth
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
-- C07 - Data quality and reconciliation
SELECT (SELECT COUNT(*) FROM #raw) AS ImportedRows,
       (SELECT COUNT(*) FROM #raw) - (SELECT COUNT(*) FROM #sales) AS ReplayRows,
       (SELECT COUNT(*) FROM #sales) AS CanonicalLines,
       COUNT(CASE WHEN LineCount = 0 THEN 1 END) AS OrdersWithoutLines,
       COUNT(CASE WHEN Status = 'Completed' AND LineCount = 0 THEN 1 END) AS CompletedWithoutLines,
       COUNT(CASE WHEN Status = 'Completed' AND CustomerID IS NULL THEN 1 END) AS CompletedWithoutCustomer,
       COUNT(CASE WHEN Status = 'Completed' AND Region IS NULL THEN 1 END) AS CompletedWithoutRegion,
       (SELECT COUNT(*) FROM #sales WHERE Discount IS NULL) AS MissingDiscounts,
       (SELECT SUM(s.Net) FROM #sales AS s JOIN #orders AS o ON o.OrderID = s.OrderID WHERE o.Status = 'Completed') AS LineRevenue,
       SUM(CASE WHEN Status = 'Completed' THEN OrderNet END) AS OrderRevenue
FROM #facts;
