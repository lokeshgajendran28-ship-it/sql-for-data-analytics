USE RetailJoinsTraining;
GO
SET NOCOUNT ON;
GO

-- I01 | INNER JOIN
SELECT o.OrderID, c.CustomerName
FROM dbo.Orders AS o
INNER JOIN dbo.Customers AS c ON c.CustomerID = o.CustomerID
ORDER BY o.OrderID;
GO

-- I02 | LEFT JOIN
SELECT e.EmployeeName, d.DepartmentName
FROM dbo.Employees AS e
LEFT JOIN dbo.Departments AS d ON d.DepartmentID = e.DepartmentID
ORDER BY e.EmployeeID;
GO

-- I03 | RIGHT JOIN
SELECT d.DepartmentName, e.EmployeeName
FROM dbo.Employees AS e
RIGHT JOIN dbo.Departments AS d ON d.DepartmentID = e.DepartmentID
ORDER BY d.DepartmentID, e.EmployeeID;
GO

-- I04 | FULL OUTER JOIN
SELECT d.DepartmentName, e.EmployeeName
FROM dbo.Departments AS d
FULL OUTER JOIN dbo.Employees AS e ON e.DepartmentID = d.DepartmentID
ORDER BY d.DepartmentID, e.EmployeeID;
GO

-- I05 | CROSS JOIN
SELECT d.DepartmentName, p.ProductName
FROM dbo.Departments AS d
CROSS JOIN dbo.Products AS p
WHERE d.DepartmentID <= 2 AND p.ProductID <= 2
ORDER BY d.DepartmentID, p.ProductID;
GO

-- I06 | SELF JOIN
SELECT e.EmployeeName, m.EmployeeName AS ManagerName
FROM dbo.Employees AS e
LEFT JOIN dbo.Employees AS m ON m.EmployeeID = e.ManagerID
ORDER BY e.EmployeeID;
GO

-- I07 | Joining multiple tables
SELECT c.CustomerName, o.OrderID, l.LineNumber, p.ProductName
FROM dbo.Customers AS c
JOIN dbo.Orders AS o ON o.CustomerID = c.CustomerID
JOIN dbo.OrderDetails AS l ON l.OrderID = o.OrderID
JOIN dbo.Products AS p ON p.ProductID = l.ProductID
WHERE o.OrderID = 101
ORDER BY l.LineNumber;
GO

-- I08 | JOIN with WHERE
SELECT o.OrderID, c.CustomerName
FROM dbo.Orders AS o
JOIN dbo.Customers AS c ON c.CustomerID = o.CustomerID
WHERE o.OrderStatus = 'Completed' AND c.City = 'Dublin'
ORDER BY o.OrderID;
GO

-- I09 | JOIN with GROUP BY and aggregates
SELECT d.DepartmentName, COUNT(e.EmployeeID) AS EmployeeCount
FROM dbo.Departments AS d
LEFT JOIN dbo.Employees AS e ON e.DepartmentID = d.DepartmentID
GROUP BY d.DepartmentID, d.DepartmentName
ORDER BY d.DepartmentID;
GO

-- I10 | Finding unmatched rows
SELECT p.ProductName
FROM dbo.Products AS p
LEFT JOIN dbo.OrderDetails AS l ON l.ProductID = p.ProductID
WHERE l.OrderID IS NULL
ORDER BY p.ProductID;
GO

-- I11 | Primary keys and foreign keys
SELECT l.OrderID, l.LineNumber, p.ProductID, p.ProductName
FROM dbo.OrderDetails AS l
JOIN dbo.Products AS p ON p.ProductID = l.ProductID
WHERE l.OrderID = 102
ORDER BY l.LineNumber;
GO

-- I12 | Common mistakes and duplicate records
SELECT COUNT(*) AS JoinedRows, COUNT(DISTINCT o.OrderID) AS OrdersWithLines
FROM dbo.Orders AS o
JOIN dbo.OrderDetails AS l ON l.OrderID = o.OrderID;
GO
