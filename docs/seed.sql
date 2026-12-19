CREATE TABLE months (month_start TEXT PRIMARY KEY);
INSERT INTO months VALUES ('2026-01-01'),('2026-02-01'),('2026-03-01'),('2026-04-01'),('2026-05-01');

CREATE TABLE products (product_id INTEGER PRIMARY KEY, product_name TEXT NOT NULL, category TEXT NOT NULL);
INSERT INTO products VALUES
(1,'Desk Lamp','Home'),(2,'Shelf','Home'),(3,'Insulated Bottle','Outdoors'),(4,'Daypack','Outdoors');

CREATE TABLE orders (order_id INTEGER PRIMARY KEY, order_date TEXT NOT NULL, customer_id INTEGER, region TEXT, status TEXT NOT NULL);
INSERT INTO orders VALUES
(101,'2026-01-05',1,'East','Completed'),(102,'2026-01-31',2,'West','Completed'),
(103,'2026-01-31',1,'East','Cancelled'),(104,'2026-02-01',1,'East','Completed'),
(105,'2026-02-08',3,'West','Completed'),(106,'2026-02-14',NULL,NULL,'Completed'),
(107,'2026-02-28',2,'West','Pending'),(108,'2026-03-31',4,'East','Cancelled'),
(109,'2026-04-01',2,'West','Completed'),(110,'2026-04-15',3,'East','Completed'),
(111,'2026-04-28',4,'West','Pending'),(112,'2026-04-30',4,'West','Pending');

-- Store source prices and discounts as integer cents.
CREATE TABLE imports (
  import_id INTEGER PRIMARY KEY, line_id INTEGER NOT NULL, order_id INTEGER NOT NULL,
  product_id INTEGER NOT NULL, qty INTEGER NOT NULL, unit_price_cents INTEGER NOT NULL, discount_cents INTEGER
);
INSERT INTO imports VALUES
(1,1,101,1,2,2500,500),(2,2,101,3,1,2000,NULL),(3,3,102,2,1,8000,0),
(4,4,103,4,1,6000,NULL),(5,5,104,4,2,6000,1000),(6,6,104,3,2,2000,0),
(7,7,105,1,1,2500,NULL),(8,8,105,1,1,2500,NULL),(9,9,106,3,1,2000,NULL),
(10,10,107,2,1,8000,NULL),(11,11,108,4,1,6000,NULL),(12,12,109,2,2,8000,1000),
(13,13,109,4,1,6000,NULL),(14,14,110,1,1,2500,0),(15,15,110,3,3,2000,500),
(16,16,112,3,1,2000,NULL),(17,5,104,4,2,6000,1000);

CREATE VIEW sales AS
WITH ranked AS (
  SELECT *, ROW_NUMBER() OVER (PARTITION BY line_id ORDER BY import_id) AS replay_rank
  FROM imports
)
SELECT r.line_id, r.order_id, p.product_id, p.product_name, p.category, r.qty,
       r.discount_cents / 100.0 AS discount,
       (r.qty * r.unit_price_cents - COALESCE(r.discount_cents, 0)) / 100.0 AS net
FROM ranked AS r
JOIN products AS p ON p.product_id = r.product_id
WHERE r.replay_rank = 1;

CREATE VIEW order_facts AS
SELECT o.*, date(o.order_date, 'start of month') AS month_start,
       COUNT(s.line_id) AS line_count, ROUND(SUM(s.net), 2) AS order_net
FROM orders AS o
LEFT JOIN sales AS s ON s.order_id = o.order_id
GROUP BY o.order_id;

-- Day 5 roster and employee hierarchy.
CREATE TABLE customers (customer_id INTEGER PRIMARY KEY, customer_name TEXT NOT NULL, home_region TEXT NOT NULL);
INSERT INTO customers VALUES
(1,'Aoife Byrne','East'),(2,'Niall Walsh','West'),(3,'Lisa Chen','East'),
(4,'Priya Shah','West'),(5,'Sean Kelly','South'),(6,'Eimear Finn','West');

CREATE TABLE employees (employee_id INTEGER PRIMARY KEY, employee_name TEXT NOT NULL, manager_id INTEGER REFERENCES employees(employee_id));
INSERT INTO employees VALUES
(1,'Morgan',NULL),(2,'Alex',1),(3,'Casey',1),(4,'Jamie',2),(5,'Robin',2),(6,'Drew',4);
