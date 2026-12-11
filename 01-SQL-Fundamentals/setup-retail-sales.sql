-- Fictional retail sales. Run once in a SQL Server session.
USE master;
GO
IF DB_ID(N'RetailSalesTraining') IS NULL
    CREATE DATABASE RetailSalesTraining;
GO
USE RetailSalesTraining;
GO
SET XACT_ABORT ON;

BEGIN TRANSACTION;

IF OBJECT_ID(N'dbo.SaleLine', N'U') IS NOT NULL
    THROW 50001, 'dbo.SaleLine already exists. The setup will not overwrite it.', 1;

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

COMMIT TRANSACTION;
