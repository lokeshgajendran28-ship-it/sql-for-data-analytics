# SQL Server Express results

Engine build 17.0.1000.7 (Express Edition (64-bit)). Setup ran twice in one session.
Every labelled batch executed in full. Tables show all rows up to 12 and the first six otherwise.

## E01 - Scalar threshold

Rows returned **2**.

| order_id | order_net |
| --- | --- |
| 104 | 150.00 |
| 109 | 210.00 |

## E02 - Scalar value in SELECT

Rows returned **7**.

| order_id | order_net | avg_order_net |
| --- | --- | --- |
| 101 | 65.00 | 93.570000 |
| 102 | 80.00 | 93.570000 |
| 104 | 150.00 | 93.570000 |
| 105 | 50.00 | 93.570000 |
| 106 | 20.00 | 93.570000 |
| 109 | 210.00 | 93.570000 |
| 110 | 80.00 | 93.570000 |

## E03 - Multiple rows with IN

Rows returned **3**.

| customer_id | customer_name |
| --- | --- |
| 1 | Aoife Byrne |
| 2 | Niall Walsh |
| 3 | Lisa Chen |

## E04 - Correlated regional average

Rows returned **2**.

| order_id | region | order_net |
| --- | --- | --- |
| 104 | East | 150.00 |
| 109 | West | 210.00 |

## E05 - Nested membership

Rows returned **3**.

| product_id | product_name |
| --- | --- |
| 1 | Desk Lamp |
| 3 | Insulated Bottle |
| 4 | Daypack |

## E06 - EXISTS for completed orders

Rows returned **3**.

| customer_id | customer_name |
| --- | --- |
| 1 | Aoife Byrne |
| 2 | Niall Walsh |
| 3 | Lisa Chen |

## E07 - Customers without orders

Rows returned **2**.

| customer_id | customer_name |
| --- | --- |
| 5 | Sean Kelly |
| 6 | Eimear Finn |

## E08 - NULL-safe NOT IN

Rows returned **2**.

| customer_id | customer_name |
| --- | --- |
| 5 | Sean Kelly |
| 6 | Eimear Finn |

## E09 - One CTE for completed orders

Rows returned **3**.

| region_label | completed_count |
| --- | --- |
| East | 3 |
| Unknown | 1 |
| West | 3 |

## E10 - Products above category average

Rows returned **2**.

| category | product_name | revenue | avg_revenue |
| --- | --- | --- | --- |
| Home | Shelf | 230.00 | 175.000000 |
| Outdoors | Daypack | 170.00 | 152.500000 |

## E11 - Recursive employee hierarchy

Rows returned **6**.

| employee_id | employee_name | manager_id | depth |
| --- | --- | --- | --- |
| 1 | Morgan | NULL | 0 |
| 2 | Alex | 1 | 1 |
| 3 | Casey | 1 | 1 |
| 4 | Jamie | 2 | 2 |
| 5 | Robin | 2 | 2 |
| 6 | Drew | 4 | 3 |

## E12 - Derived table versus CTE

Rows returned **3**.

| region_label | completed_count |
| --- | --- |
| East | 3 |
| Unknown | 1 |
| West | 3 |

## E13 - Customers spending above average

Rows returned **3**.

| customer_id | customer_name | spend | avg_spend |
| --- | --- | --- | --- |
| 2 | Niall Walsh | 290.00 | 105.830000 |
| 1 | Aoife Byrne | 215.00 | 105.830000 |
| 3 | Lisa Chen | 130.00 | 105.830000 |

## E14 - Monthly revenue analysis

Rows returned **5**.

| month_start | revenue | prior_revenue | growth_pct |
| --- | --- | --- | --- |
| 2026-01-01 | 145.00 | NULL | NULL |
| 2026-02-01 | 220.00 | 145.00 | 51.720000 |
| 2026-03-01 | 0.00 | 220.00 | -100.000000 |
| 2026-04-01 | 290.00 | 0.00 | NULL |
| 2026-05-01 | 0.00 | 290.00 | -100.000000 |

## E15 - Customer segmentation

Rows returned **6**.

| customer_id | customer_name | spend | segment |
| --- | --- | --- | --- |
| 2 | Niall Walsh | 290.00 | High |
| 1 | Aoife Byrne | 215.00 | High |
| 3 | Lisa Chen | 130.00 | Active |
| 4 | Priya Shah | 0.00 | No completed spend |
| 5 | Sean Kelly | 0.00 | No completed spend |
| 6 | Eimear Finn | 0.00 | No completed spend |

## P01 - Which completed orders are below the completed-order average? Return order ID and net.

Rows returned **5**.

| order_id | order_net |
| --- | --- |
| 101 | 65.00 |
| 102 | 80.00 |
| 105 | 50.00 |
| 106 | 20.00 |
| 110 | 80.00 |

## P02 - Find the highest-value completed order or orders, keeping ties.

Rows returned **1**.

| order_id | order_net |
| --- | --- |
| 109 | 210.00 |

## P03 - Show each product with its units across completed orders. Include products with no sales.

Rows returned **4**.

| product_id | product_name | units |
| --- | --- | --- |
| 1 | Desk Lamp | 5 |
| 2 | Shelf | 3 |
| 3 | Insulated Bottle | 7 |
| 4 | Daypack | 3 |

## P04 - List registered customers who placed a pending order. Use IN.

Rows returned **2**.

| customer_id | customer_name |
| --- | --- |
| 2 | Niall Walsh |
| 4 | Priya Shah |

## P05 - List registered customers who placed a cancelled order. Use EXISTS.

Rows returned **2**.

| customer_id | customer_name |
| --- | --- |
| 1 | Aoife Byrne |
| 4 | Priya Shah |

## P06 - Find all customers without a completed order, including customers with pending orders.

Rows returned **3**.

| customer_id | customer_name |
| --- | --- |
| 4 | Priya Shah |
| 5 | Sean Kelly |
| 6 | Eimear Finn |

## P07 - Find pending orders that have no line details.

Rows returned **1**.

| order_id |
| --- |
| 111 |

## P08 - List products that never appear on a cancelled order. Use nested membership with NOT IN.

Rows returned **3**.

| product_id | product_name |
| --- | --- |
| 1 | Desk Lamp |
| 2 | Shelf |
| 3 | Insulated Bottle |

## P09 - Find the customer's most recent order for each registered customer with orders. Keep date ties.

Rows returned **4**.

| customer_id | order_id | order_date |
| --- | --- | --- |
| 1 | 104 | 2026-02-01 |
| 2 | 109 | 2026-04-01 |
| 3 | 110 | 2026-04-15 |
| 4 | 112 | 2026-04-30 |

## P10 - Return orders with a line worth more than €75. Use EXISTS so each order appears once.

Rows returned **4**.

| order_id | status |
| --- | --- |
| 102 | Completed |
| 104 | Completed |
| 107 | Pending |
| 109 | Completed |

## P11 - Return the completed order count for each registered customer, including zero.

Rows returned **6**.

| customer_id | customer_name | completed_count |
| --- | --- | --- |
| 1 | Aoife Byrne | 2 |
| 2 | Niall Walsh | 2 |
| 3 | Lisa Chen | 2 |
| 4 | Priya Shah | 0 |
| 5 | Sean Kelly | 0 |
| 6 | Eimear Finn | 0 |

## P12 - Find completed orders worth less than the average in their own region, matching NULL regions.

Rows returned **4**.

| order_id | region | order_net |
| --- | --- | --- |
| 101 | East | 65.00 |
| 102 | West | 80.00 |
| 105 | West | 50.00 |
| 110 | East | 80.00 |

## P13 - Show all sales lines whose order exceeds €100 in net value. Include line ID, order ID and net.

Rows returned **4**.

| line_id | order_id | net |
| --- | --- | --- |
| 5 | 104 | 110.00 |
| 6 | 104 | 40.00 |
| 12 | 109 | 150.00 |
| 13 | 109 | 60.00 |

## P14 - Return the registered customers whose completed spend is below the customer average.

Rows returned **3**.

| customer_id | customer_name | spend | avg_spend |
| --- | --- | --- | --- |
| 4 | Priya Shah | 0.00 | 105.830000 |
| 5 | Sean Kelly | 0.00 | 105.830000 |
| 6 | Eimear Finn | 0.00 | 105.830000 |

## P15 - List all products at or below their category average revenue.

Rows returned **2**.

| category | product_name | revenue | avg_revenue |
| --- | --- | --- | --- |
| Home | Desk Lamp | 120.00 | 175.000000 |
| Outdoors | Insulated Bottle | 135.00 | 152.500000 |

## P16 - Use a CTE to list completed orders with at least two lines.

Rows returned **5**.

| order_id | line_count |
| --- | --- |
| 101 | 2 |
| 104 | 2 |
| 105 | 2 |
| 109 | 2 |
| 110 | 2 |

## P17 - Count pending orders by region using a derived table.

Rows returned **1**.

| region_label | pending_count |
| --- | --- |
| West | 3 |

## P18 - Return the busiest completed-order month or months. Count orders before finding the maximum.

Rows returned **1**.

| month_start | completed_count |
| --- | --- |
| 2026-02-01 | 3 |

## P19 - List calendar months with zero completed revenue.

Rows returned **2**.

| month_start | revenue |
| --- | --- |
| 2026-03-01 | 0.00 |
| 2026-05-01 | 0.00 |

## P20 - Calculate the euro change from the previous month for every calendar month.

Rows returned **5**.

| month_start | revenue | revenue_change |
| --- | --- | --- |
| 2026-01-01 | 145.00 | NULL |
| 2026-02-01 | 220.00 | 75.00 |
| 2026-03-01 | 0.00 | -220.00 |
| 2026-04-01 | 290.00 | 290.00 |
| 2026-05-01 | 0.00 | -290.00 |

## P21 - Summarize registered customers and revenue by home region.

Rows returned **3**.

| home_region | customer_count | registered_revenue |
| --- | --- | --- |
| East | 2 | 345.00 |
| South | 1 | 0.00 |
| West | 3 | 290.00 |

## P22 - List registered customers with at least €200 in completed spend.

Rows returned **2**.

| customer_id | customer_name | spend |
| --- | --- | --- |
| 2 | Niall Walsh | 290.00 |
| 1 | Aoife Byrne | 215.00 |

## P23 - Calculate completed average order value by order region using a CTE.

Rows returned **3**.

| region_label | avg_order_value |
| --- | --- |
| East | 98.330000 |
| Unknown | 20.000000 |
| West | 113.330000 |

## P24 - Find regions with completed revenue above the average regional total, including the unknown region.

Rows returned **2**.

| region_label | revenue |
| --- | --- |
| West | 340.00 |
| East | 295.00 |

## P25 - Show monthly revenue from guest checkouts. Include months without guest revenue.

Rows returned **5**.

| month_start | guest_revenue |
| --- | --- |
| 2026-01-01 | 0.00 |
| 2026-02-01 | 20.00 |
| 2026-03-01 | 0.00 |
| 2026-04-01 | 0.00 |
| 2026-05-01 | 0.00 |

## P26 - Return all employees at depth two using a recursive CTE.

Rows returned **2**.

| employee_id | employee_name |
| --- | --- |
| 4 | Jamie |
| 5 | Robin |

## P27 - Summarize employee counts by depth using a recursive CTE.

Rows returned **4**.

| depth | employees_at_depth |
| --- | --- |
| 0 | 1 |
| 1 | 2 |
| 2 | 2 |
| 3 | 1 |

## P28 - List descendants of employee 2 with relative depth. Exclude employee 2 from the result.

Rows returned **3**.

| employee_id | employee_name | depth |
| --- | --- | --- |
| 4 | Jamie | 1 |
| 5 | Robin | 1 |
| 6 | Drew | 2 |

## P29 - Find catalogue products representing at least half the completed revenue in their category.

Rows returned **2**.

| category | product_name | revenue | category_revenue |
| --- | --- | --- | --- |
| Home | Shelf | 230.00 | 350.00 |
| Outdoors | Daypack | 170.00 | 305.00 |

## P30 - Reconcile completed revenue between the order and deduplicated line grains. Return both totals and the difference.

Rows returned **1**.

| order_total | line_total | difference |
| --- | --- | --- |
| 655.00 | 655.00 | 0.00 |

## C01 - Customers spending above average

Rows returned **3**.

| customer_id | customer_name | spend | avg_spend |
| --- | --- | --- | --- |
| 2 | Niall Walsh | 290.00 | 105.830000 |
| 1 | Aoife Byrne | 215.00 | 105.830000 |
| 3 | Lisa Chen | 130.00 | 105.830000 |

## C02 - Products above category average

Rows returned **2**.

| category | product_name | revenue | avg_revenue |
| --- | --- | --- | --- |
| Home | Shelf | 230.00 | 175.000000 |
| Outdoors | Daypack | 170.00 | 152.500000 |

## C03 - Customers without orders

Rows returned **2**.

| customer_id | customer_name |
| --- | --- |
| 5 | Sean Kelly |
| 6 | Eimear Finn |

## C04 - Monthly revenue analysis

Rows returned **5**.

| month_start | revenue | prior_revenue | growth_pct |
| --- | --- | --- | --- |
| 2026-01-01 | 145.00 | NULL | NULL |
| 2026-02-01 | 220.00 | 145.00 | 51.720000 |
| 2026-03-01 | 0.00 | 220.00 | -100.000000 |
| 2026-04-01 | 290.00 | 0.00 | NULL |
| 2026-05-01 | 0.00 | 290.00 | -100.000000 |

## C05 - Customer segmentation

Rows returned **6**.

| customer_id | customer_name | spend | segment |
| --- | --- | --- | --- |
| 2 | Niall Walsh | 290.00 | High |
| 1 | Aoife Byrne | 215.00 | High |
| 3 | Lisa Chen | 130.00 | Active |
| 4 | Priya Shah | 0.00 | No completed spend |
| 5 | Sean Kelly | 0.00 | No completed spend |
| 6 | Eimear Finn | 0.00 | No completed spend |

## C06 - Regional sales performance

Rows returned **3**.

| region_label | order_count | revenue | revenue_share_pct |
| --- | --- | --- | --- |
| West | 3 | 340.00 | 51.910000 |
| East | 3 | 295.00 | 45.040000 |
| Unknown | 1 | 20.00 | 3.050000 |

## V01 - Retail and hierarchy assertions

Rows returned **1**.

| reconciliation | guest_null_and_absence | recursion |
| --- | --- | --- |
| PASS | PASS | PASS |
