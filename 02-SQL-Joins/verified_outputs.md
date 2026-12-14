# SQL Server Express execution results

Engine Express Edition (64-bit) / 17.0.1000.7. The fixture ran twice, with all worked queries checked against the expected rows after each setup. The tables below show the second run. NULL marks a missing value.

## I01 - INNER JOIN

| OrderID | CustomerName |
| --- | --- |
| 101 | Aoife Byrne |
| 102 | Niall Walsh |
| 103 | Aoife Byrne |
| 104 | Lisa Chen |
| 105 | Priya Shah |
| 106 | Niall Walsh |
| 107 | Lisa Chen |
| 108 | Priya Shah |

## I02 - LEFT JOIN

| EmployeeName | DepartmentName |
| --- | --- |
| Maeve Ryan | Retail |
| Omar Ali | Retail |
| Eva Nolan | Operations |
| Sam Ortiz | NULL |

## I03 - RIGHT JOIN

| DepartmentName | EmployeeName |
| --- | --- |
| Retail | Maeve Ryan |
| Retail | Omar Ali |
| Operations | Eva Nolan |
| Marketing | NULL |

## I04 - FULL OUTER JOIN

| DepartmentName | EmployeeName |
| --- | --- |
| NULL | Sam Ortiz |
| Retail | Maeve Ryan |
| Retail | Omar Ali |
| Operations | Eva Nolan |
| Marketing | NULL |

## I05 - CROSS JOIN

| DepartmentName | ProductName |
| --- | --- |
| Retail | Desk Lamp |
| Retail | Laptop Stand |
| Operations | Desk Lamp |
| Operations | Laptop Stand |

## I06 - SELF JOIN

| EmployeeName | ManagerName |
| --- | --- |
| Maeve Ryan | NULL |
| Omar Ali | Maeve Ryan |
| Eva Nolan | NULL |
| Sam Ortiz | Eva Nolan |

## I07 - Joining multiple tables

| CustomerName | OrderID | LineNumber | ProductName |
| --- | --- | --- | --- |
| Aoife Byrne | 101 | 1 | Desk Lamp |
| Aoife Byrne | 101 | 2 | USB-C Cable |

## I08 - JOIN with WHERE

| OrderID | CustomerName |
| --- | --- |
| 101 | Aoife Byrne |
| 103 | Aoife Byrne |
| 107 | Lisa Chen |

## I09 - JOIN with GROUP BY and aggregates

| DepartmentName | EmployeeCount |
| --- | --- |
| Retail | 2 |
| Operations | 1 |
| Marketing | 0 |

## I10 - Finding unmatched rows

| ProductName |
| --- |
| Monitor Arm |

## I11 - Primary keys and foreign keys

| OrderID | LineNumber | ProductID | ProductName |
| --- | --- | --- | --- |
| 102 | 1 | 2 | Laptop Stand |
| 102 | 2 | 4 | Wireless Mouse |

## I12 - Common mistakes and duplicate records

| JoinedRows | OrdersWithLines |
| --- | --- |
| 9 | 7 |

## B01 - List all customers and their order IDs, including customers with no orders.

| CustomerName | OrderID |
| --- | --- |
| Aoife Byrne | 101 |
| Aoife Byrne | 103 |
| Niall Walsh | 102 |
| Niall Walsh | 106 |
| Lisa Chen | 104 |
| Lisa Chen | 107 |
| Priya Shah | 105 |
| Priya Shah | 108 |
| Sean Kelly | NULL |

## B02 - Show orders 101 through 103 with their assigned employees.

| OrderID | EmployeeName |
| --- | --- |
| 101 | Omar Ali |
| 102 | Maeve Ryan |
| 103 | Omar Ali |

## B03 - Use a right join to show every employee and their department.

| EmployeeName | DepartmentName |
| --- | --- |
| Maeve Ryan | Retail |
| Omar Ali | Retail |
| Eva Nolan | Operations |
| Sam Ortiz | NULL |

## B04 - Create every pairing of Galway customers and Accessories products.

| CustomerName | ProductName |
| --- | --- |
| Priya Shah | USB-C Cable |
| Priya Shah | Wireless Mouse |
| Priya Shah | Desk Mat |

## B05 - List employees who have managers and show each manager's name.

| EmployeeName | ManagerName |
| --- | --- |
| Omar Ali | Maeve Ryan |
| Sam Ortiz | Eva Nolan |

## B06 - Find customers who have never placed an order.

| CustomerName |
| --- |
| Sean Kelly |

## B07 - Show the product, quantity and charged unit price for order 102.

| ProductName | Quantity | UnitPrice |
| --- | --- | --- |
| Laptop Stand | 2 | 35.00 |
| Wireless Mouse | 1 | 25.00 |

## M01 - Count completed orders for every customer, including zero counts.

| CustomerName | CompletedOrders |
| --- | --- |
| Aoife Byrne | 2 |
| Niall Walsh | 2 |
| Lisa Chen | 1 |
| Priya Shah | 0 |
| Sean Kelly | 0 |

## M02 - Show only unmatched departments and employees in a single result.

| DepartmentName | EmployeeName |
| --- | --- |
| NULL | Sam Ortiz |
| Marketing | NULL |

## M03 - Show line count and line value for every order, including empty orders.

| OrderID | LineCount | LineValue |
| --- | --- | --- |
| 101 | 2 | 65.00 |
| 102 | 2 | 95.00 |
| 103 | 1 | 56.00 |
| 104 | 1 | 20.00 |
| 105 | 1 | 45.00 |
| 106 | 1 | 36.00 |
| 107 | 1 | 36.00 |
| 108 | 0 | 0.00 |

## M04 - Show each product sold on completed orders and its total units sold.

| ProductName | UnitsSold |
| --- | --- |
| Desk Lamp | 1 |
| Laptop Stand | 2 |
| USB-C Cable | 5 |
| Wireless Mouse | 3 |
| Desk Mat | 2 |

## M05 - Find orders with more than one line.

| OrderID | LineCount |
| --- | --- |
| 101 | 2 |
| 102 | 2 |

## M06 - Show pairs of different customers living in the same city, once per pair.

| City | CustomerA | CustomerB |
| --- | --- | --- |
| Cork | Niall Walsh | Sean Kelly |
| Dublin | Aoife Byrne | Lisa Chen |

## M07 - Show November pending orders with their customer and line count.

| OrderID | CustomerName | LineCount |
| --- | --- | --- |
| 104 | Lisa Chen | 1 |
| 108 | Priya Shah | 0 |

## A01 - For Finance, report November completed order count and revenue per buying customer.

| CustomerName | CompletedOrders | Revenue |
| --- | --- | --- |
| Niall Walsh | 2 | 131.00 |
| Aoife Byrne | 2 | 121.00 |

## A02 - For Merchandising, show every product with zero completed November units.

| ProductName |
| --- |
| Desk Mat |
| Monitor Arm |

## A03 - For Operations, count completed orders handled by each department, including zero counts.

| DepartmentName | HandledOrders |
| --- | --- |
| Retail | 4 |
| Operations | 0 |
| Marketing | 0 |

## A04 - For Finance, calculate November average completed order value by customer city.

| City | AverageOrderValue |
| --- | --- |
| Cork | 65.50 |
| Dublin | 60.50 |

## A05 - For Sales Operations, find completed orders without an assigned employee.

| OrderID | CustomerName |
| --- | --- |
| 107 | Lisa Chen |

## A06 - For pricing review, measure November completed revenue and the gap to current list prices by category.

| Category | Revenue | GapToCurrentList |
| --- | --- | --- |
| Accessories | 137.00 | 7.00 |
| Home Office | 115.00 | 2.00 |

## C01 - November sales summary

| CompletedOrders | Units | Revenue | AverageOrderValue |
| --- | --- | --- | --- |
| 4 | 11 | 252.00 | 63.00 |

## C02 - November category sales

| Category | Units | Revenue |
| --- | --- | --- |
| Accessories | 8 | 137.00 |
| Home Office | 3 | 115.00 |

## C03 - November completed orders by customer city

| City | CompletedOrders |
| --- | --- |
| Cork | 2 |
| Dublin | 2 |
| Galway | 0 |

## C04 - November pending orders with no lines

| OrderID | CustomerName | OrderDate |
| --- | --- | --- |
| 108 | Priya Shah | 2026-11-28 |
