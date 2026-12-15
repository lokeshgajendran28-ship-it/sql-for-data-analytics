-- E01 · Show a company benchmark on each receipt
SELECT SaleID, Revenue, SUM(Revenue) OVER () AS CompanyRevenue
FROM #Retail ORDER BY SaleID;
GO

-- E02 · Reset the benchmark by region
SELECT SaleID, Region, Revenue, SUM(Revenue) OVER (PARTITION BY Region) AS RegionRevenue
FROM #Retail ORDER BY Region, SaleID;
GO

-- E03 · Sequence a customer's receipts
SELECT CustomerID, SaleID, SaleDate,
       ROW_NUMBER() OVER (PARTITION BY CustomerID ORDER BY SaleDate, SaleID) AS ReceiptNo
FROM #Retail ORDER BY CustomerID, ReceiptNo;
GO

-- E04 · Compare ranking methods on tied receipts
SELECT SaleID, Revenue,
       ROW_NUMBER() OVER (ORDER BY Revenue DESC, SaleID) AS RowNo,
       RANK() OVER (ORDER BY Revenue DESC) AS CompetitionRank,
       DENSE_RANK() OVER (ORDER BY Revenue DESC) AS PriceBand
FROM #Retail WHERE MonthStart = '20250101' AND ProductID = 8 ORDER BY Revenue DESC, SaleID;
GO

-- E05 · Look backward and forward across calendar months
SELECT MonthStart, Region, Revenue,
       LAG(Revenue) OVER (PARTITION BY Region ORDER BY MonthStart) AS PreviousRevenue,
       LEAD(Revenue) OVER (PARTITION BY Region ORDER BY MonthStart) AS NextRevenue
FROM #Monthly ORDER BY Region, MonthStart;
GO

-- E06 · Split customers into spend quartiles
WITH spend AS (
    SELECT CustomerID, SUM(Revenue) AS Revenue FROM #Retail GROUP BY CustomerID
)
SELECT CustomerID, Revenue, NTILE(4) OVER (ORDER BY Revenue DESC, CustomerID) AS Quartile
FROM spend ORDER BY Revenue DESC, CustomerID;
GO

-- E07 · Compare mean receipt value and discount coverage
SELECT SaleID, Region, DiscountPct,
       AVG(Revenue) OVER (PARTITION BY Region) AS MeanReceipt,
       COUNT(*) OVER (PARTITION BY Region) AS Receipts,
       COUNT(DiscountPct) OVER (PARTITION BY Region) AS ReportedDiscounts
FROM #Retail ORDER BY Region, SaleID;
GO

-- E08 · Compare first and last receipts per customer
SELECT CustomerID, SaleID,
       FIRST_VALUE(Revenue) OVER (PARTITION BY CustomerID ORDER BY SaleDate, SaleID) AS FirstRevenue,
       LAST_VALUE(Revenue) OVER (PARTITION BY CustomerID ORDER BY SaleDate, SaleID
           ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING) AS LastRevenue
FROM #Retail ORDER BY CustomerID, SaleDate, SaleID;
GO

-- E09 · Compare physical rows with date peers
SELECT SaleID, SaleDate, Revenue,
       SUM(Revenue) OVER (ORDER BY SaleDate, SaleID ROWS UNBOUNDED PRECEDING) AS RowTotal,
       SUM(Revenue) OVER (ORDER BY SaleDate RANGE UNBOUNDED PRECEDING) AS DayTotal
FROM #Retail WHERE MonthStart = '20250101' ORDER BY SaleDate, SaleID;
GO

-- E10 · Compare grouped output with receipt-level output
SELECT Region, SUM(Revenue) AS RegionRevenue FROM #Retail GROUP BY Region ORDER BY Region;
GO
