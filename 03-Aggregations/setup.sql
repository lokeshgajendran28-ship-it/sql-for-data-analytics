SET NOCOUNT ON;
DROP TABLE IF EXISTS #facts, #sales, #raw, #orders, #products, #months;

CREATE TABLE #months (MonthStart date PRIMARY KEY);
INSERT #months VALUES ('20260101'),('20260201'),('20260301'),('20260401'),('20260501');

CREATE TABLE #products (
    ProductID int PRIMARY KEY,
    ProductName varchar(30) NOT NULL,
    Category varchar(20) NOT NULL
);
INSERT #products VALUES
(1,'Desk Lamp','Home'),(2,'Shelf','Home'),(3,'Insulated Bottle','Outdoors'),(4,'Daypack','Outdoors');

CREATE TABLE #orders (
    OrderID int PRIMARY KEY,
    OrderDate date NOT NULL,
    CustomerID int NULL,
    Region varchar(12) NULL,
    Status varchar(12) NOT NULL
);
INSERT #orders VALUES
(101,'20260105',1,'East','Completed'),(102,'20260131',2,'West','Completed'),
(103,'20260131',1,'East','Cancelled'),(104,'20260201',1,'East','Completed'),
(105,'20260208',3,'West','Completed'),(106,'20260214',NULL,NULL,'Completed'),
(107,'20260228',2,'West','Pending'),(108,'20260331',4,'East','Cancelled'),
(109,'20260401',2,'West','Completed'),(110,'20260415',3,'East','Completed'),
(111,'20260428',4,'West','Pending'),(112,'20260430',4,'West','Pending');

-- A repeated LineID is a replay. The first import is canonical in this feed.
CREATE TABLE #raw (
    ImportID int PRIMARY KEY,
    LineID int NOT NULL,
    OrderID int NOT NULL,
    ProductID int NOT NULL,
    Qty int NOT NULL,
    UnitPrice decimal(9,2) NOT NULL,
    Discount decimal(9,2) NULL
);
INSERT #raw VALUES
(1,1,101,1,2,25,5),(2,2,101,3,1,20,NULL),(3,3,102,2,1,80,0),
(4,4,103,4,1,60,NULL),(5,5,104,4,2,60,10),(6,6,104,3,2,20,0),
(7,7,105,1,1,25,NULL),(8,8,105,1,1,25,NULL),(9,9,106,3,1,20,NULL),
(10,10,107,2,1,80,NULL),(11,11,108,4,1,60,NULL),(12,12,109,2,2,80,10),
(13,13,109,4,1,60,NULL),(14,14,110,1,1,25,0),(15,15,110,3,3,20,5),
(16,16,112,3,1,20,NULL),(17,5,104,4,2,60,10);

WITH Ranked AS (
    SELECT *, ROW_NUMBER() OVER (PARTITION BY LineID ORDER BY ImportID) AS ReplayRank
    FROM #raw
)
SELECT r.LineID, r.OrderID, p.ProductID, p.ProductName, p.Category, r.Qty, r.Discount,
       CAST(r.Qty * r.UnitPrice - COALESCE(r.Discount, 0) AS decimal(12,2)) AS Net
INTO #sales
FROM Ranked AS r
JOIN #products AS p ON p.ProductID = r.ProductID
WHERE r.ReplayRank = 1;

-- Keep all order headers. Missing detail stays NULL for reconciliation.
SELECT o.OrderID, o.OrderDate, DATEFROMPARTS(YEAR(o.OrderDate), MONTH(o.OrderDate), 1) AS MonthStart,
       o.CustomerID, o.Region, o.Status, COUNT(s.LineID) AS LineCount,
       CAST(SUM(s.Net) AS decimal(14,2)) AS OrderNet
INTO #facts
FROM #orders AS o
LEFT JOIN #sales AS s ON s.OrderID = o.OrderID
GROUP BY o.OrderID, o.OrderDate, o.CustomerID, o.Region, o.Status;
