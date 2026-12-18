-- E01 - COUNT()
SELECT COUNT(*) AS Orders, COUNT(CustomerID) AS IdentifiedOrders FROM #facts;
GO
-- E02 - COUNT(DISTINCT)
SELECT COUNT(DISTINCT CustomerID) AS KnownBuyers FROM #facts WHERE Status = 'Completed';
GO
-- E03 - SUM()
SELECT SUM(OrderNet) AS Revenue FROM #facts WHERE Status = 'Completed';
GO
-- E04 - AVG()
SELECT CAST(AVG(OrderNet) AS decimal(14,2)) AS AOV FROM #facts WHERE Status = 'Completed';
GO
-- E05 - MIN() and MAX()
SELECT MIN(OrderNet) AS Smallest, MAX(OrderNet) AS Largest FROM #facts WHERE Status = 'Completed';
GO
-- E06 - GROUP BY
SELECT Status, COUNT(*) AS Orders FROM #facts GROUP BY Status ORDER BY Status;
GO
-- E07 - GROUP BY multiple columns
SELECT MonthStart, Status, COUNT(*) AS Orders FROM #facts GROUP BY MonthStart, Status ORDER BY MonthStart, Status;
GO
-- E08 - HAVING
SELECT Region, SUM(OrderNet) AS Revenue FROM #facts WHERE Status = 'Completed' GROUP BY Region HAVING SUM(OrderNet) >= 300 ORDER BY Region;
GO
-- E09 - WHERE vs HAVING
SELECT Region, COUNT(*) AS CompletedOrders FROM #facts WHERE Status = 'Completed' GROUP BY Region HAVING COUNT(*) >= 3 ORDER BY Region;
GO
-- E10 - CASE WHEN
SELECT OrderID, CASE WHEN Status = 'Completed' THEN 'Recognised' ELSE 'Excluded' END AS RevenueTreatment FROM #facts ORDER BY OrderID;
GO
-- E11 - Conditional aggregation
SELECT COUNT(*) AS TotalOrders, SUM(CASE WHEN Status = 'Completed' THEN 1 ELSE 0 END) AS CompletedOrders FROM #facts;
GO
-- E12 - NULL handling
SELECT COUNT(*) - COUNT(Discount) AS MissingDiscounts, SUM(COALESCE(Discount, 0)) AS TotalDiscount FROM #sales;
GO
-- E13 - Date-based aggregation
SELECT MonthStart, SUM(OrderNet) AS Revenue FROM #facts WHERE Status = 'Completed' GROUP BY MonthStart ORDER BY MonthStart;
GO
-- E14 - Revenue and KPI calculations
SELECT SUM(OrderNet) AS Revenue, COUNT(*) AS CompletedOrders, CAST(SUM(OrderNet) / NULLIF(COUNT(*), 0) AS decimal(14,2)) AS AOV FROM #facts WHERE Status = 'Completed';
GO
-- E15 - ROLLUP
SELECT CASE WHEN GROUPING(Region) = 1 THEN 'All regions' ELSE COALESCE(Region, 'Unknown') END AS RegionLabel, SUM(OrderNet) AS Revenue FROM #facts WHERE Status = 'Completed' GROUP BY ROLLUP(Region) ORDER BY GROUPING(Region), Region;
GO
-- E16 - GROUPING SETS
SELECT MonthStart, CASE WHEN GROUPING(Region) = 1 THEN 'All regions' ELSE COALESCE(Region, 'Unknown') END AS RegionLabel, SUM(OrderNet) AS Revenue FROM #facts WHERE Status = 'Completed' GROUP BY GROUPING SETS ((MonthStart), (Region), ()) ORDER BY GROUPING(MonthStart), MonthStart, GROUPING(Region), Region;
