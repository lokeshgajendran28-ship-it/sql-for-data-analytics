SET NOCOUNT ON;
DROP TABLE IF EXISTS #Monthly, #Retail, #RawSales, #Sales, #Customers, #Products, #Regions, #Months;

CREATE TABLE #Regions (Region varchar(12) PRIMARY KEY);
INSERT #Regions VALUES ('East'), ('South'), ('West');

CREATE TABLE #Customers (
    CustomerID int PRIMARY KEY,
    CustomerName varchar(40) NOT NULL,
    Region varchar(12) NOT NULL
);
-- The first five customers carry forward from Day 2.
INSERT #Customers VALUES
    (1,'Aoife Byrne','East'), (2,'Niall Walsh','South'), (3,'Lisa Chen','East'),
    (4,'Priya Shah','West'), (5,'Sean Kelly','South'), (6,'Eimear Finn','West'),
    (7,'Sam Ortiz','East'), (8,'Eva Nolan','South'), (9,'Omar Ali','West');

CREATE TABLE #Products (
    ProductID int PRIMARY KEY,
    ProductName varchar(40) NOT NULL,
    Category varchar(20) NOT NULL,
    UnitPrice decimal(9,2) NOT NULL
);
INSERT #Products VALUES
    (1,'Desk Lamp','Home Office',45), (2,'Laptop Stand','Home Office',36),
    (3,'USB-C Cable','Accessories',12), (4,'Wireless Mouse','Accessories',28),
    (5,'Desk Mat','Accessories',20), (6,'Monitor Arm','Home Office',65),
    (7,'Notebook','Stationery',8), (8,'Pen Set','Stationery',8);

CREATE TABLE #Months (MonthStart date PRIMARY KEY);
INSERT #Months
SELECT DATEFROMPARTS(2025, m, 1)
FROM (VALUES (1),(2),(3),(4),(5),(6),(7),(8),(9),(10),(11),(12)) AS n(m);

CREATE TABLE #Sales (
    SaleID int PRIMARY KEY,
    SaleDate date NOT NULL,
    MonthStart date NOT NULL,
    CustomerID int NOT NULL,
    ProductID int NOT NULL,
    Quantity int NOT NULL,
    Revenue decimal(12,2) NOT NULL,
    DiscountPct decimal(5,2) NULL
);

-- A sale is one single-product receipt. November and December have extra units.
-- West has no posted receipts in April. NULL discount means the source omitted it.
INSERT #Sales
SELECT MONTH(m.MonthStart) * 1000 + c.CustomerID * 10 + p.ProductID,
       DATEADD(day, 3 * (p.ProductID % 5), m.MonthStart), m.MonthStart,
       c.CustomerID, p.ProductID, q.Quantity,
       ROUND(q.Quantity * p.UnitPrice * (1 - COALESCE(d.DiscountPct, 0) / 100), 2),
       d.DiscountPct
FROM #Months AS m
CROSS JOIN #Customers AS c
CROSS JOIN #Products AS p
CROSS APPLY (VALUES (1 + (MONTH(m.MonthStart) + c.CustomerID + p.ProductID) % 3
    + CASE WHEN MONTH(m.MonthStart) IN (11,12) THEN 2 ELSE 0 END)) AS q(Quantity)
CROSS APPLY (VALUES (CAST(CASE WHEN p.ProductID = 3 THEN NULL
    WHEN p.ProductID = 5 THEN 10 ELSE 0 END AS decimal(5,2)))) AS d(DiscountPct)
WHERE NOT (c.Region = 'West' AND MONTH(m.MonthStart) = 4)
  AND (c.CustomerID + p.ProductID + MONTH(m.MonthStart)) % 4 <> 0;

-- The raw feed includes three later imports of the same business key.
SELECT SaleID AS ImportID, s.* INTO #RawSales FROM #Sales AS s;
ALTER TABLE #RawSales ADD PRIMARY KEY (ImportID);
INSERT #RawSales
SELECT TOP (3) SaleID + 100000, s.* FROM #Sales AS s ORDER BY SaleID;

SELECT s.*, c.CustomerName, c.Region, p.ProductName, p.Category
INTO #Retail
FROM #Sales AS s
JOIN #Customers AS c ON c.CustomerID = s.CustomerID
JOIN #Products AS p ON p.ProductID = s.ProductID;

SELECT m.MonthStart, r.Region, COALESCE(SUM(s.Revenue), 0) AS Revenue
INTO #Monthly
FROM #Months AS m CROSS JOIN #Regions AS r
LEFT JOIN #Retail AS s ON s.MonthStart = m.MonthStart AND s.Region = r.Region
GROUP BY m.MonthStart, r.Region;
