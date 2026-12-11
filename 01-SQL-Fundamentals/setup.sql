-- Fictional retail sales and a separate customer/order practice fixture.
USE master;
GO
IF DB_ID(N'RetailSalesTraining') IS NULL
    CREATE DATABASE RetailSalesTraining;
GO
USE RetailSalesTraining;
GO
SET XACT_ABORT ON;

BEGIN TRANSACTION;

IF OBJECT_ID(N'dbo.SaleLine', N'U') IS NULL
BEGIN

    CREATE TABLE dbo.SaleLine (
        SaleLineID int IDENTITY(1,1) PRIMARY KEY,
        SaleDate date NOT NULL,
        ProductName nvarchar(80) NOT NULL,
        Category nvarchar(40) NOT NULL,
        City nvarchar(40) NOT NULL,
        Quantity smallint NOT NULL CHECK (Quantity > 0),
        UnitPriceEUR decimal(9,2) NOT NULL CHECK (UnitPriceEUR >= 0)
    );

    INSERT INTO dbo.SaleLine
        (SaleDate, ProductName, Category, City, Quantity, UnitPriceEUR)
    VALUES
        ('20260103', N'Wireless Mouse', N'Accessories', N'Dublin', 3, 24.90),
        ('20260104', N'USB-C Hub', N'Accessories', N'Cork', 2, 39.50),
        ('20260105', N'Monitor 24-inch', N'Displays', N'Dublin', 1, 159.00),
        ('20260106', N'Mechanical Keyboard', N'Accessories', N'Galway', 2, 69.00),
        ('20260107', N'Office Chair', N'Furniture', N'Limerick', 1, 189.00),
        ('20260107', N'Laptop Stand', N'Furniture', N'Dublin', 4, 29.95),
        ('20260108', N'Monitor 27-inch', N'Displays', N'Cork', 2, 229.00),
        ('20260109', N'Wireless Mouse', N'Accessories', N'Limerick', 4, 24.90),
        ('20260110', N'Desk Lamp', N'Furniture', N'Galway', 3, 34.50),
        ('20260111', N'USB-C Hub', N'Accessories', N'Dublin', 1, 39.50),
        ('20260112', N'Office Chair', N'Furniture', N'Cork', 2, 189.00),
        ('20260112', N'Monitor 24-inch', N'Displays', N'Galway', 1, 159.00);

END;

-- The original SaleLine table has no order or customer identifier.
-- Use this separate fixture for order and customer exercises only.
IF OBJECT_ID(N'dbo.OrderPractice', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.OrderPractice (
        OrderLineID int PRIMARY KEY,
        OrderID int NOT NULL,
        CustomerID int NULL,
        ProductName nvarchar(80) NOT NULL,
        Quantity smallint NOT NULL CHECK (Quantity > 0),
        UnitPriceEUR decimal(9,2) NOT NULL CHECK (UnitPriceEUR >= 0)
    );

    INSERT INTO dbo.OrderPractice
        (OrderLineID, OrderID, CustomerID, ProductName, Quantity, UnitPriceEUR)
    VALUES
        (1, 1001, 101, N'Wireless Mouse', 2, 24.90),
        (2, 1001, 101, N'USB-C Hub', 1, 39.50),
        (3, 1002, 102, N'Laptop Stand', 1, 29.95),
        (4, 1003, 101, N'Monitor 24-inch', 1, 159.00),
        (5, 1003, 101, N'USB-C Hub', 2, 39.50),
        (6, 1004, NULL, N'Desk Lamp', 1, 34.50),
        (7, 1005, 103, N'Office Chair', 1, 189.00),
        (8, 1005, 103, N'Wireless Mouse', 1, 24.90);
END;

COMMIT TRANSACTION;
