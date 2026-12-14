USE RetailJoinsTraining;
GO
SET NOCOUNT ON;
GO

-- C01 | November sales summary
SELECT COUNT(DISTINCT o.OrderID) AS CompletedOrders, SUM(l.Quantity) AS Units,
    SUM(l.Quantity * l.UnitPrice) AS Revenue,
    CAST(SUM(l.Quantity * l.UnitPrice) / NULLIF(COUNT(DISTINCT o.OrderID), 0)
        AS decimal(12,2)) AS AverageOrderValue
FROM dbo.Orders AS o
LEFT JOIN dbo.OrderDetails AS l ON l.OrderID = o.OrderID
WHERE o.OrderStatus = 'Completed' AND o.OrderDate >= '20261101' AND o.OrderDate < '20261201';
GO

-- C02 | November category sales
SELECT p.Category, SUM(l.Quantity) AS Units, SUM(l.Quantity * l.UnitPrice) AS Revenue
FROM dbo.Orders AS o
JOIN dbo.OrderDetails AS l ON l.OrderID = o.OrderID
JOIN dbo.Products AS p ON p.ProductID = l.ProductID
WHERE o.OrderStatus = 'Completed' AND o.OrderDate >= '20261101' AND o.OrderDate < '20261201'
GROUP BY p.Category
ORDER BY Revenue DESC, p.Category;
GO

-- C03 | November completed orders by customer city
SELECT c.City, COUNT(o.OrderID) AS CompletedOrders
FROM dbo.Customers AS c
LEFT JOIN dbo.Orders AS o
    ON o.CustomerID = c.CustomerID AND o.OrderStatus = 'Completed'
    AND o.OrderDate >= '20261101' AND o.OrderDate < '20261201'
GROUP BY c.City
ORDER BY c.City;
GO

-- C04 | November pending orders with no lines
SELECT o.OrderID, c.CustomerName, o.OrderDate
FROM dbo.Orders AS o
JOIN dbo.Customers AS c ON c.CustomerID = o.CustomerID
LEFT JOIN dbo.OrderDetails AS l ON l.OrderID = o.OrderID
WHERE o.OrderStatus = 'Pending' AND o.OrderDate >= '20261101' AND o.OrderDate < '20261201'
    AND l.OrderID IS NULL
ORDER BY o.OrderID;
GO
