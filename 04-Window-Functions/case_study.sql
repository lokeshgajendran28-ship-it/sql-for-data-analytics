-- C01 · Reconcile the receipt feed
SELECT (SELECT COUNT(*) FROM #RawSales) AS ImportedRows, COUNT(*) AS CleanReceipts,
       SUM(Quantity) AS Units, SUM(Revenue) AS Revenue FROM #Retail;
GO

-- C02 · Read the company revenue trend
WITH monthly AS (
    SELECT MonthStart, SUM(Revenue) AS Revenue FROM #Monthly GROUP BY MonthStart
), trend AS (
    SELECT *, LAG(Revenue) OVER (ORDER BY MonthStart) AS PriorRevenue,
       AVG(Revenue) OVER (ORDER BY MonthStart ROWS BETWEEN 2 PRECEDING AND CURRENT ROW) AS RollingMean
    FROM monthly
)
SELECT MonthStart, Revenue, RollingMean, CAST(100.0 * CAST(Revenue - PriorRevenue AS decimal(19,2))
    / NULLIF(CAST(PriorRevenue AS decimal(19,2)), 0) AS decimal(12,2)) AS GrowthPct
FROM trend ORDER BY MonthStart;
GO

-- C03 · Find category leaders for stock review
WITH totals AS (
    SELECT Category, ProductName, SUM(Quantity) AS Units, SUM(Revenue) AS Revenue
    FROM #Retail GROUP BY Category, ProductName
), ranked AS (
    SELECT *, DENSE_RANK() OVER (PARTITION BY Category ORDER BY Revenue DESC) AS Position FROM totals
)
SELECT Category, ProductName, Units, Revenue FROM ranked WHERE Position = 1 ORDER BY Category, ProductName;
GO

-- C04 · Compare annual regional contribution
SELECT Region, SUM(Revenue) AS Revenue,
       RANK() OVER (ORDER BY SUM(Revenue) DESC) AS AnnualRank
FROM #Monthly GROUP BY Region ORDER BY AnnualRank, Region;
GO
