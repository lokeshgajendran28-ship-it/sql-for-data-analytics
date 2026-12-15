-- Check fixture grain and replay count.
IF (SELECT COUNT(*) FROM #Retail) <> 630 OR
   (SELECT COUNT(*) FROM #RawSales) <> (SELECT COUNT(*) FROM #Retail) + 3
    THROW 51000, 'Unexpected fixture or import count', 1;

-- Check peers and deterministic row positions independently of the retail distribution.
SELECT id, ROW_NUMBER() OVER (ORDER BY amount DESC, id) AS rn,
       RANK() OVER (ORDER BY amount DESC) AS r,
       DENSE_RANK() OVER (ORDER BY amount DESC) AS dr
INTO #RankCheck FROM (VALUES (1, 50), (2, 50), (3, 30)) AS v(id, amount);
IF EXISTS (SELECT id, rn, r, dr FROM #RankCheck
           EXCEPT SELECT * FROM (VALUES (1,1,1,1),(2,2,1,1),(3,3,3,2)) AS expected(id,rn,r,dr))
    THROW 51001, 'Ranking ties or stable ordering failed', 1;

SELECT id, SUM(amount) OVER (ORDER BY dayno, id ROWS UNBOUNDED PRECEDING) AS row_total,
       SUM(amount) OVER (ORDER BY dayno RANGE UNBOUNDED PRECEDING) AS peer_total,
       LAST_VALUE(amount) OVER (ORDER BY dayno, id ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING) AS last_amount,
       LAG(amount) OVER (ORDER BY dayno, id) AS prior_amount,
       COUNT(amount) OVER () AS known_count
INTO #FrameCheck FROM (VALUES (1,1,10),(2,1,20),(3,2,NULL),(4,3,40)) AS v(id,dayno,amount);
IF EXISTS (SELECT * FROM #FrameCheck
           EXCEPT SELECT * FROM (VALUES (1,10,30,40,NULL,3),(2,30,30,40,10,3),
               (3,30,30,40,20,3),(4,70,70,40,NULL,3)) AS expected(id,rt,pt,lv,lag,known))
    THROW 51002, 'Frame or NULL handling failed', 1;

IF NOT EXISTS (
    SELECT 1 FROM (
        SELECT MonthStart, Revenue, LAG(Revenue) OVER (ORDER BY MonthStart) AS PriorRevenue
        FROM #Monthly WHERE Region = 'West'
    ) AS trend
    WHERE MonthStart = '20250501' AND Revenue > 0 AND PriorRevenue = 0
      AND (Revenue - PriorRevenue) / NULLIF(PriorRevenue, 0) IS NULL
)
    THROW 51003, 'Zero-baseline recovery failed', 1;

SELECT * INTO #ReplayCheck FROM #RawSales;
WITH numbered AS (
    SELECT *, ROW_NUMBER() OVER (PARTITION BY SaleID ORDER BY ImportID) AS rn FROM #ReplayCheck
)
DELETE numbered WHERE rn > 1;
IF @@ROWCOUNT <> 3 OR (SELECT COUNT(*) FROM #ReplayCheck) <> (SELECT COUNT(*) FROM #Sales)
   OR EXISTS (SELECT SaleID, SaleDate, CustomerID, ProductID, Quantity, Revenue, DiscountPct FROM #ReplayCheck
              EXCEPT SELECT SaleID, SaleDate, CustomerID, ProductID, Quantity, Revenue, DiscountPct FROM #Sales)
    THROW 51004, 'Replay removal failed', 1;
DROP TABLE #RankCheck, #FrameCheck, #ReplayCheck;
SELECT 'PASS' AS EdgeCaseChecks;
GO
