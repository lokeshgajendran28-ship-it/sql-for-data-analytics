-- Q01 · Keep receipt detail beside the company average
-- Use an empty window over receipt revenue.
SELECT SaleID, Revenue, AVG(Revenue) OVER () AS MeanReceipt FROM #Retail ORDER BY SaleID;
GO

-- Q02 · Show monthly revenue beside each receipt
-- Partition the sum on the receipt month.
SELECT SaleID, MonthStart, Revenue, SUM(Revenue) OVER (PARTITION BY MonthStart) AS MonthRevenue FROM #Retail ORDER BY SaleID;
GO

-- Q03 · Count receipts by category without collapsing rows
-- Count all rows in each category partition.
SELECT SaleID, Category, COUNT(*) OVER (PARTITION BY Category) AS Receipts FROM #Retail ORDER BY Category, SaleID;
GO

-- Q04 · Check discount reporting by product
-- Count only known discounts, including recorded zeros.
SELECT ProductID, SaleID, DiscountPct, COUNT(DiscountPct) OVER (PARTITION BY ProductID) AS ReportedDiscounts FROM #Retail ORDER BY ProductID, SaleID;
GO

-- Q05 · Number receipts from newest to oldest in each region
-- Use SaleID to settle equal dates.
SELECT Region, SaleID, SaleDate, ROW_NUMBER() OVER (PARTITION BY Region ORDER BY SaleDate DESC, SaleID DESC) AS RecentNo FROM #Retail ORDER BY Region, RecentNo;
GO

-- Q06 · Rank January receipts by quantity with gaps
-- Use quantity alone to define peers.
SELECT SaleID, Quantity, RANK() OVER (ORDER BY Quantity DESC) AS QuantityRank FROM #Retail WHERE MonthStart = '20250101' ORDER BY Quantity DESC, SaleID;
GO

-- Q07 · Assign consecutive quantity bands to January receipts
-- Use DENSE_RANK so each distinct quantity is one band.
SELECT SaleID, Quantity, DENSE_RANK() OVER (ORDER BY Quantity DESC) AS QuantityBand FROM #Retail WHERE MonthStart = '20250101' ORDER BY Quantity DESC, SaleID;
GO

-- Q08 · Show each region's previous month revenue
-- Use the complete month grid and retain the opening NULL.
SELECT Region, MonthStart, Revenue, LAG(Revenue) OVER (PARTITION BY Region ORDER BY MonthStart) AS PriorRevenue FROM #Monthly ORDER BY Region, MonthStart;
GO

-- Q09 · Show each region's following month revenue
-- Use LEAD and leave the final month open-ended.
SELECT Region, MonthStart, Revenue, LEAD(Revenue) OVER (PARTITION BY Region ORDER BY MonthStart) AS NextRevenue FROM #Monthly ORDER BY Region, MonthStart;
GO

-- Q10 · Compare each receipt with its category average
-- Partition the receipt average by category.
SELECT Category, SaleID, Revenue, AVG(Revenue) OVER (PARTITION BY Category) AS CategoryMean FROM #Retail ORDER BY Category, SaleID;
GO

-- Q11 · Build a regional year-to-date revenue series
-- Add months from the start of each regional partition.
SELECT Region, MonthStart, Revenue, SUM(Revenue) OVER (PARTITION BY Region ORDER BY MonthStart ROWS UNBOUNDED PRECEDING) AS YtdRevenue FROM #Monthly ORDER BY Region, MonthStart;
GO

-- Q12 · Smooth each region's revenue over three months
-- Include the current month and up to two prior months.
SELECT Region, MonthStart, Revenue, AVG(Revenue) OVER (PARTITION BY Region ORDER BY MonthStart ROWS BETWEEN 2 PRECEDING AND CURRENT ROW) AS RollingThreeMonths FROM #Monthly ORDER BY Region, MonthStart;
GO

-- Q13 · Find exactly two highest-value receipts per category
-- Rank in a CTE and filter after the window runs.
WITH ranked AS (
    SELECT Category, SaleID, Revenue, ROW_NUMBER() OVER (PARTITION BY Category ORDER BY Revenue DESC, SaleID) AS Position
    FROM #Retail
)
SELECT * FROM ranked WHERE Position <= 2 ORDER BY Category, Position;
GO

-- Q14 · Find all receipts in the two highest distinct revenue bands per category
-- Dense ranks retain every tie at the cutoff.
WITH ranked AS (
    SELECT Category, SaleID, Revenue, DENSE_RANK() OVER (PARTITION BY Category ORDER BY Revenue DESC) AS Band
    FROM #Retail
)
SELECT * FROM ranked WHERE Band <= 2 ORDER BY Category, Band, SaleID;
GO

-- Q15 · Identify replayed sale IDs and the import to discard
-- Keep the earliest ImportID within each business key.
WITH imports AS (
    SELECT SaleID, ImportID, ROW_NUMBER() OVER (PARTITION BY SaleID ORDER BY ImportID) AS ImportNo
    FROM #RawSales
)
SELECT * FROM imports WHERE ImportNo > 1 ORDER BY SaleID, ImportID;
GO

-- Q16 · Show the earliest recorded purchase date for each receipt's customer
-- Order customer history with the receipt key as a tie-breaker.
SELECT CustomerID, SaleID, FIRST_VALUE(SaleDate) OVER (PARTITION BY CustomerID ORDER BY SaleDate, SaleID) AS FirstPurchase FROM #Retail ORDER BY CustomerID, SaleID;
GO

-- Q17 · Show the most recent product bought by each receipt's customer
-- Extend LAST_VALUE to the end of each customer's history.
SELECT CustomerID, SaleID, LAST_VALUE(ProductName) OVER (
    PARTITION BY CustomerID ORDER BY SaleDate, SaleID
    ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING) AS LatestProduct
FROM #Retail ORDER BY CustomerID, SaleID;
GO

-- Q18 · Create four prospecting tiers using lifetime units
-- Aggregate first, then bucket customers with a stable tie-breaker.
WITH units AS (
    SELECT CustomerID, SUM(Quantity) AS Units FROM #Retail GROUP BY CustomerID
)
SELECT CustomerID, Units, NTILE(4) OVER (ORDER BY Units DESC, CustomerID) AS Tier FROM units ORDER BY Tier, Units DESC, CustomerID;
GO

-- Q19 · Find the elapsed days until each customer's next purchase
-- Use LEAD before DATEDIFF and keep the final gap unknown.
SELECT CustomerID, SaleID, SaleDate, DATEDIFF(day, SaleDate,
       LEAD(SaleDate) OVER (PARTITION BY CustomerID ORDER BY SaleDate, SaleID)) AS DaysUntilNext
FROM #Retail ORDER BY CustomerID, SaleDate, SaleID;
GO

-- Q20 · Show each region's share of company monthly revenue
-- Divide each regional figure by its same-month company total.
SELECT MonthStart, Region, Revenue,
       CAST(100.0 * CAST(Revenue AS decimal(19,2)) /
          NULLIF(CAST(SUM(Revenue) OVER (PARTITION BY MonthStart) AS decimal(19,2)), 0) AS decimal(9,2)) AS SharePct
FROM #Monthly ORDER BY MonthStart, Region;
GO

-- Q21 · Report month-over-month revenue growth by region
-- Lag a complete month series. A zero or missing baseline leaves growth undefined.
WITH prior AS (
    SELECT *, LAG(Revenue) OVER (PARTITION BY Region ORDER BY MonthStart) AS PriorRevenue FROM #Monthly
)
SELECT Region, MonthStart, Revenue, PriorRevenue,
       CAST(100.0 * CAST(Revenue - PriorRevenue AS decimal(19,2)) /
          NULLIF(CAST(PriorRevenue AS decimal(19,2)), 0) AS decimal(12,2)) AS GrowthPct
FROM prior ORDER BY Region, MonthStart;
GO

-- Q22 · Create a three-month baseline that excludes the current month
-- Use an explicit trailing frame and report deviations only when three prior months exist.
WITH baseline AS (
    SELECT *, AVG(Revenue) OVER (PARTITION BY Region ORDER BY MonthStart ROWS BETWEEN 3 PRECEDING AND 1 PRECEDING) AS MeanPrior,
              COUNT(*) OVER (PARTITION BY Region ORDER BY MonthStart ROWS BETWEEN 3 PRECEDING AND 1 PRECEDING) AS PriorMonths
    FROM #Monthly
)
SELECT Region, MonthStart, Revenue, MeanPrior, Revenue - MeanPrior AS Difference
FROM baseline WHERE PriorMonths = 3 ORDER BY Region, MonthStart;
GO

-- Q23 · Find every top-performing region per month
-- Use competition rank so a monthly tie stays visible.
WITH ranked AS (
    SELECT *, RANK() OVER (PARTITION BY MonthStart ORDER BY Revenue DESC) AS Position FROM #Monthly
)
SELECT MonthStart, Region, Revenue FROM ranked WHERE Position = 1 ORDER BY MonthStart, Region;
GO

-- Q24 · Find the products that first bring cumulative category revenue to 80 percent
-- Compute cumulative revenue at product grain. Include the crossing product.
WITH products AS (
    SELECT Category, ProductID, SUM(Revenue) AS Revenue FROM #Retail GROUP BY Category, ProductID
), contribution AS (
    SELECT *, SUM(Revenue) OVER (PARTITION BY Category ORDER BY Revenue DESC, ProductID ROWS UNBOUNDED PRECEDING) AS RunningRevenue,
              SUM(Revenue) OVER (PARTITION BY Category) AS CategoryRevenue
    FROM products
)
SELECT * FROM contribution
WHERE RunningRevenue - Revenue < 0.80 * CategoryRevenue
ORDER BY Category, Revenue DESC, ProductID;
GO

-- Q25 · Remove repeated imports from a scratch copy and reconcile revenue
-- Delete later imports only, then compare the retained count and sales value to the clean feed.
DROP TABLE IF EXISTS #DedupWork;
SELECT * INTO #DedupWork FROM #RawSales;
WITH imports AS (
    SELECT *, ROW_NUMBER() OVER (PARTITION BY SaleID ORDER BY ImportID) AS ImportNo
    FROM #DedupWork
)
DELETE FROM imports WHERE ImportNo > 1;
DECLARE @Removed int = @@ROWCOUNT;
SELECT @Removed AS Removed, COUNT(*) AS KeptRows, SUM(Revenue) AS KeptRevenue,
       SUM(Revenue) - (SELECT SUM(Revenue) FROM #Retail) AS RevenueDifference FROM #DedupWork;
DROP TABLE #DedupWork;
GO

-- Q26 · Create a customer reactivation list at year end
-- Take the latest receipt and apply a 20-day inactivity threshold as of December 31.
WITH latest AS (
    SELECT CustomerID, CustomerName, SaleDate, ROW_NUMBER() OVER (PARTITION BY CustomerID ORDER BY SaleDate DESC, SaleID DESC) AS Position
    FROM #Retail
)
SELECT CustomerID, CustomerName, SaleDate, DATEDIFF(day, SaleDate, '20251231') AS DaysInactive
FROM latest WHERE Position = 1 AND DATEDIFF(day, SaleDate, '20251231') >= 20 ORDER BY CustomerID;
GO

-- Q27 · Track sales recovery following an inactive regional month
-- Use LAG on the full calendar, then filter for a zero-to-positive transition.
WITH trend AS (
    SELECT *, LAG(Revenue) OVER (PARTITION BY Region ORDER BY MonthStart) AS PriorRevenue FROM #Monthly
)
SELECT Region, MonthStart, Revenue AS RecoveredRevenue
FROM trend WHERE PriorRevenue = 0 AND Revenue > 0 ORDER BY Region, MonthStart;
GO

-- Q28 · Measure the change in each region's share between January and December
-- Compute same-month denominators before comparing endpoints within a region.
WITH shares AS (
    SELECT *, CAST(100.0 * CAST(Revenue AS decimal(19,2)) /
           NULLIF(CAST(SUM(Revenue) OVER (PARTITION BY MonthStart) AS decimal(19,2)), 0) AS decimal(9,2)) AS SharePct
    FROM #Monthly WHERE MonthStart IN ('20250101', '20251201')
), endpoints AS (
    SELECT *, LAG(SharePct) OVER (PARTITION BY Region ORDER BY MonthStart) AS JanuarySharePct FROM shares
)
SELECT Region, JanuarySharePct, SharePct AS DecemberSharePct, SharePct - JanuarySharePct AS PercentagePointChange
FROM endpoints WHERE MonthStart = '20251201' ORDER BY Region;
GO

-- Q29 · Audit stretches of consecutive calendar months with sales
-- Use row numbering on active months to form consecutive-month groups.
WITH active AS (
    SELECT Region, MonthStart,
           DATEDIFF(month, '20250101', MonthStart)
             - ROW_NUMBER() OVER (PARTITION BY Region ORDER BY MonthStart) AS StreakKey
    FROM #Monthly WHERE Revenue > 0
)
SELECT Region, MIN(MonthStart) AS FirstMonth, MAX(MonthStart) AS LastMonth, COUNT(*) AS ActiveMonths
FROM active GROUP BY Region, StreakKey ORDER BY Region, FirstMonth;
GO

-- Q30 · Quantify each category's contribution to the October-to-November lift
-- Aggregate endpoints by category before calculating the share of the total change.
WITH category_month AS (
    SELECT Category, MonthStart, SUM(Revenue) AS Revenue
    FROM #Retail WHERE MonthStart IN ('20251001','20251101') GROUP BY Category, MonthStart
), changes AS (
    SELECT *, Revenue - LAG(Revenue) OVER (PARTITION BY Category ORDER BY MonthStart) AS RevenueChange FROM category_month
)
SELECT Category, RevenueChange,
       CAST(100.0 * CAST(RevenueChange AS decimal(19,2)) /
         NULLIF(CAST(SUM(RevenueChange) OVER () AS decimal(19,2)), 0) AS decimal(9,2)) AS ShareOfLiftPct
FROM changes WHERE MonthStart = '20251101' ORDER BY RevenueChange DESC, Category;
GO
