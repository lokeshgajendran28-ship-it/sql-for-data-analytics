USE master;
GO
IF DB_ID(N'RetailJoinsTraining') IS NULL
    CREATE DATABASE RetailJoinsTraining;
GO
USE RetailJoinsTraining;
GO
SET XACT_ABORT ON;
SET NOCOUNT ON;

-- Refresh only the six Day 2 fixture tables, in dependency order.
BEGIN TRANSACTION;

DROP TABLE IF EXISTS dbo.OrderDetails, dbo.Orders, dbo.Products, dbo.Customers,
    dbo.Employees, dbo.Departments;

CREATE TABLE dbo.Customers (
    CustomerID int PRIMARY KEY,
    CustomerName nvarchar(60) NOT NULL,
    City nvarchar(30) NOT NULL
);
CREATE TABLE dbo.Departments (
    DepartmentID int PRIMARY KEY,
    DepartmentName nvarchar(40) NOT NULL
);
CREATE TABLE dbo.Employees (
    EmployeeID int PRIMARY KEY,
    EmployeeName nvarchar(60) NOT NULL,
    DepartmentID int NULL REFERENCES dbo.Departments (DepartmentID),
    ManagerID int NULL REFERENCES dbo.Employees (EmployeeID)
);
CREATE TABLE dbo.Products (
    ProductID int PRIMARY KEY,
    ProductName nvarchar(60) NOT NULL,
    Category nvarchar(40) NOT NULL,
    ListPrice decimal(9,2) NOT NULL CHECK (ListPrice >= 0)
);
CREATE TABLE dbo.Orders (
    OrderID int PRIMARY KEY,
    CustomerID int NOT NULL REFERENCES dbo.Customers (CustomerID),
    EmployeeID int NULL REFERENCES dbo.Employees (EmployeeID),
    OrderDate date NOT NULL,
    OrderStatus varchar(12) NOT NULL CHECK (OrderStatus IN ('Completed', 'Pending', 'Cancelled'))
);
CREATE TABLE dbo.OrderDetails (
    OrderID int NOT NULL REFERENCES dbo.Orders (OrderID),
    LineNumber int NOT NULL CHECK (LineNumber > 0),
    ProductID int NOT NULL REFERENCES dbo.Products (ProductID),
    Quantity int NOT NULL CHECK (Quantity > 0),
    UnitPrice decimal(9,2) NOT NULL CHECK (UnitPrice >= 0),
    PRIMARY KEY (OrderID, LineNumber)
);

INSERT dbo.Customers VALUES
    (1, 'Aoife Byrne', 'Dublin'), (2, 'Niall Walsh', 'Cork'),
    (3, 'Lisa Chen', 'Dublin'), (4, 'Priya Shah', 'Galway'),
    (5, 'Sean Kelly', 'Cork');
INSERT dbo.Departments VALUES (1, 'Retail'), (2, 'Operations'), (3, 'Marketing');
INSERT dbo.Employees VALUES
    (1, 'Maeve Ryan', 1, NULL), (2, 'Omar Ali', 1, 1),
    (3, 'Eva Nolan', 2, NULL), (4, 'Sam Ortiz', NULL, 3);
INSERT dbo.Products VALUES
    (1, 'Desk Lamp', 'Home Office', 45.00), (2, 'Laptop Stand', 'Home Office', 36.00),
    (3, 'USB-C Cable', 'Accessories', 12.00), (4, 'Wireless Mouse', 'Accessories', 28.00),
    (5, 'Desk Mat', 'Accessories', 20.00), (6, 'Monitor Arm', 'Home Office', 65.00);
INSERT dbo.Orders VALUES
    (101, 1, 2, '20261103', 'Completed'), (102, 2, 1, '20261105', 'Completed'),
    (103, 1, 2, '20261112', 'Completed'), (104, 3, NULL, '20261115', 'Pending'),
    (105, 4, 1, '20261121', 'Cancelled'), (106, 2, 2, '20261125', 'Completed'),
    (107, 3, NULL, '20261202', 'Completed'), (108, 4, 1, '20261128', 'Pending');
INSERT dbo.OrderDetails VALUES
    (101, 1, 1, 1, 45.00), (101, 2, 3, 2, 10.00),
    (102, 1, 2, 2, 35.00), (102, 2, 4, 1, 25.00),
    (103, 1, 4, 2, 28.00), (104, 1, 5, 1, 20.00),
    (105, 1, 1, 1, 45.00), (106, 1, 3, 3, 12.00),
    (107, 1, 5, 2, 18.00);

COMMIT TRANSACTION;
GO
