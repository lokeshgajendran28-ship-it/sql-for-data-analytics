USE RetailJoinsTraining;
GO
SET NOCOUNT ON;
GO

-- B01 | List all customers and their order IDs, including customers with no orders.
SELECT c.CustomerName, o.OrderID
FROM dbo.Customers AS c
LEFT JOIN dbo.Orders AS o ON o.CustomerID = c.CustomerID
ORDER BY c.CustomerID, o.OrderID;
GO

-- B02 | Show orders 101 through 103 with their assigned employees.
SELECT o.OrderID, e.EmployeeName
FROM dbo.Orders AS o
JOIN dbo.Employees AS e ON e.EmployeeID = o.EmployeeID
WHERE o.OrderID BETWEEN 101 AND 103
ORDER BY o.OrderID;
GO

-- B03 | Use a right join to show every employee and their department.
SELECT e.EmployeeName, d.DepartmentName
FROM dbo.Departments AS d
RIGHT JOIN dbo.Employees AS e ON e.DepartmentID = d.DepartmentID
ORDER BY e.EmployeeID;
GO

-- B04 | Create every pairing of Galway customers and Accessories products.
SELECT c.CustomerName, p.ProductName
FROM dbo.Customers AS c
CROSS JOIN dbo.Products AS p
WHERE c.City = 'Galway' AND p.Category = 'Accessories'
ORDER BY c.CustomerID, p.ProductID;
GO

-- B05 | List employees who have managers and show each manager's name.
SELECT e.EmployeeName, m.EmployeeName AS ManagerName
FROM dbo.Employees AS e
JOIN dbo.Employees AS m ON m.EmployeeID = e.ManagerID
ORDER BY e.EmployeeID;
GO

-- B06 | Find customers who have never placed an order.
SELECT c.CustomerName
FROM dbo.Customers AS c
LEFT JOIN dbo.Orders AS o ON o.CustomerID = c.CustomerID
WHERE o.OrderID IS NULL
ORDER BY c.CustomerID;
GO

-- B07 | Show the product, quantity and charged unit price for order 102.
SELECT p.ProductName, l.Quantity, l.UnitPrice
FROM dbo.OrderDetails AS l
JOIN dbo.Products AS p ON p.ProductID = l.ProductID
WHERE l.OrderID = 102
ORDER BY l.LineNumber;
GO

-- M01 | Count completed orders for every customer, including zero counts.
SELECT c.CustomerName, COUNT(o.OrderID) AS CompletedOrders
FROM dbo.Customers AS c
LEFT JOIN dbo.Orders AS o
    ON o.CustomerID = c.CustomerID AND o.OrderStatus = 'Completed'
GROUP BY c.CustomerID, c.CustomerName
ORDER BY c.CustomerID;
GO

-- M02 | Show only unmatched departments and employees in a single result.
SELECT d.DepartmentName, e.EmployeeName
FROM dbo.Departments AS d
FULL OUTER JOIN dbo.Employees AS e ON e.DepartmentID = d.DepartmentID
WHERE d.DepartmentID IS NULL OR e.EmployeeID IS NULL
ORDER BY d.DepartmentID, e.EmployeeID;
GO

-- M03 | Show line count and line value for every order, including empty orders.
SELECT o.OrderID, COUNT(l.LineNumber) AS LineCount,
    COALESCE(SUM(l.Quantity * l.UnitPrice), 0) AS LineValue
FROM dbo.Orders AS o
LEFT JOIN dbo.OrderDetails AS l ON l.OrderID = o.OrderID
GROUP BY o.OrderID
ORDER BY o.OrderID;
GO

-- M04 | Show each product sold on completed orders and its total units sold.
SELECT p.ProductName, SUM(l.Quantity) AS UnitsSold
FROM dbo.Products AS p
JOIN dbo.OrderDetails AS l ON l.ProductID = p.ProductID
JOIN dbo.Orders AS o ON o.OrderID = l.OrderID
WHERE o.OrderStatus = 'Completed'
GROUP BY p.ProductID, p.ProductName
ORDER BY p.ProductID;
GO

-- M05 | Find orders with more than one line.
SELECT o.OrderID, COUNT(l.LineNumber) AS LineCount
FROM dbo.Orders AS o
JOIN dbo.OrderDetails AS l ON l.OrderID = o.OrderID
GROUP BY o.OrderID
HAVING COUNT(l.LineNumber) > 1
ORDER BY o.OrderID;
GO

-- M06 | Show pairs of different customers living in the same city, once per pair.
SELECT a.City, a.CustomerName AS CustomerA, b.CustomerName AS CustomerB
FROM dbo.Customers AS a
JOIN dbo.Customers AS b ON b.City = a.City AND a.CustomerID < b.CustomerID
ORDER BY a.City, a.CustomerID, b.CustomerID;
GO

-- M07 | Show November pending orders with their customer and line count.
SELECT o.OrderID, c.CustomerName, COUNT(l.LineNumber) AS LineCount
FROM dbo.Orders AS o
JOIN dbo.Customers AS c ON c.CustomerID = o.CustomerID
LEFT JOIN dbo.OrderDetails AS l ON l.OrderID = o.OrderID
WHERE o.OrderStatus = 'Pending' AND o.OrderDate >= '20261101' AND o.OrderDate < '20261201'
GROUP BY o.OrderID, c.CustomerName
ORDER BY o.OrderID;
GO

-- A01 | For Finance, report November completed order count and revenue per buying customer.
SELECT c.CustomerName, COUNT(DISTINCT o.OrderID) AS CompletedOrders,
    SUM(l.Quantity * l.UnitPrice) AS Revenue
FROM dbo.Customers AS c
JOIN dbo.Orders AS o ON o.CustomerID = c.CustomerID
LEFT JOIN dbo.OrderDetails AS l ON l.OrderID = o.OrderID
WHERE o.OrderStatus = 'Completed' AND o.OrderDate >= '20261101' AND o.OrderDate < '20261201'
GROUP BY c.CustomerID, c.CustomerName
ORDER BY Revenue DESC, c.CustomerID;
GO

-- A02 | For Merchandising, show every product with zero completed November units.
SELECT p.ProductName
FROM dbo.Products AS p
LEFT JOIN (
    SELECT l.ProductID, SUM(l.Quantity) AS UnitsSold
    FROM dbo.OrderDetails AS l
    JOIN dbo.Orders AS o ON o.OrderID = l.OrderID
    WHERE o.OrderStatus = 'Completed' AND o.OrderDate >= '20261101' AND o.OrderDate < '20261201'
    GROUP BY l.ProductID
) AS sales ON sales.ProductID = p.ProductID
WHERE sales.ProductID IS NULL
ORDER BY p.ProductID;
GO

-- A03 | For Operations, count completed orders handled by each department, including zero counts.
SELECT d.DepartmentName, COUNT(o.OrderID) AS HandledOrders
FROM dbo.Departments AS d
LEFT JOIN dbo.Employees AS e ON e.DepartmentID = d.DepartmentID
LEFT JOIN dbo.Orders AS o ON o.EmployeeID = e.EmployeeID AND o.OrderStatus = 'Completed'
GROUP BY d.DepartmentID, d.DepartmentName
ORDER BY d.DepartmentID;
GO

-- A04 | For Finance, calculate November average completed order value by customer city.
SELECT c.City, CAST(AVG(order_values.OrderValue) AS decimal(12,2)) AS AverageOrderValue
FROM dbo.Customers AS c
JOIN (
    SELECT o.OrderID, o.CustomerID, COALESCE(SUM(l.Quantity * l.UnitPrice), 0) AS OrderValue
    FROM dbo.Orders AS o
    LEFT JOIN dbo.OrderDetails AS l ON l.OrderID = o.OrderID
    WHERE o.OrderStatus = 'Completed' AND o.OrderDate >= '20261101' AND o.OrderDate < '20261201'
    GROUP BY o.OrderID, o.CustomerID
) AS order_values ON order_values.CustomerID = c.CustomerID
GROUP BY c.City
ORDER BY c.City;
GO

-- A05 | For Sales Operations, find completed orders without an assigned employee.
SELECT o.OrderID, c.CustomerName
FROM dbo.Orders AS o
JOIN dbo.Customers AS c ON c.CustomerID = o.CustomerID
LEFT JOIN dbo.Employees AS e ON e.EmployeeID = o.EmployeeID
WHERE o.OrderStatus = 'Completed' AND e.EmployeeID IS NULL
ORDER BY o.OrderID;
GO

-- A06 | For pricing review, measure November completed revenue and the gap to current list prices by category.
SELECT p.Category, SUM(l.Quantity * l.UnitPrice) AS Revenue,
    SUM(l.Quantity * (p.ListPrice - l.UnitPrice)) AS GapToCurrentList
FROM dbo.Orders AS o
JOIN dbo.OrderDetails AS l ON l.OrderID = o.OrderID
JOIN dbo.Products AS p ON p.ProductID = l.ProductID
WHERE o.OrderStatus = 'Completed' AND o.OrderDate >= '20261101' AND o.OrderDate < '20261201'
GROUP BY p.Category
ORDER BY p.Category;
GO
