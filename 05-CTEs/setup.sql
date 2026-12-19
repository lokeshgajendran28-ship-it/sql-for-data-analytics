-- Run 03-Aggregations/setup.sql first in the same session.
SET NOCOUNT ON;
DROP TABLE IF EXISTS #d5_customers, #d5_employees, #d5_orders, #d5_products, #d5_sales, #d5_months, #d5_order_facts;

CREATE TABLE #d5_customers (customer_id int PRIMARY KEY, customer_name varchar(40) NOT NULL, home_region varchar(12) NOT NULL);
INSERT INTO #d5_customers VALUES
(1,'Aoife Byrne','East'),(2,'Niall Walsh','West'),(3,'Lisa Chen','East'),
(4,'Priya Shah','West'),(5,'Sean Kelly','South'),(6,'Eimear Finn','West');

CREATE TABLE #d5_employees (employee_id int PRIMARY KEY, employee_name varchar(40) NOT NULL, manager_id int NULL);
INSERT INTO #d5_employees VALUES
(1,'Morgan',NULL),(2,'Alex',1),(3,'Casey',1),(4,'Jamie',2),(5,'Robin',2),(6,'Drew',4);

SELECT OrderID AS order_id, OrderDate AS order_date, CustomerID AS customer_id, Region AS region, Status AS status
INTO #d5_orders FROM #orders;
SELECT ProductID AS product_id, ProductName AS product_name, Category AS category
INTO #d5_products FROM #products;
SELECT LineID AS line_id, OrderID AS order_id, ProductID AS product_id, Qty AS qty, Net AS net
INTO #d5_sales FROM #sales;
SELECT MonthStart AS month_start INTO #d5_months FROM #months;
SELECT OrderID AS order_id, MonthStart AS month_start, CustomerID AS customer_id,
       Region AS region, Status AS status, OrderNet AS order_net
INTO #d5_order_facts FROM #facts;
