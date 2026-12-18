# SQL Server Express results

Engine build 17.0.1000.7 (Express Edition (64-bit)). Setup ran twice in one session.
Every row from each labelled batch is shown. NULL denotes a SQL NULL.

## E01

E01 - COUNT()

Rows returned **1**.

| Orders | IdentifiedOrders |
| --- | --- |
| 12 | 11 |

## E02

E02 - COUNT(DISTINCT)

Rows returned **1**.

| KnownBuyers |
| --- |
| 3 |

## E03

E03 - SUM()

Rows returned **1**.

| Revenue |
| --- |
| 655.00 |

## E04

E04 - AVG()

Rows returned **1**.

| AOV |
| --- |
| 93.57 |

## E05

E05 - MIN() and MAX()

Rows returned **1**.

| Smallest | Largest |
| --- | --- |
| 20.00 | 210.00 |

## E06

E06 - GROUP BY

Rows returned **3**.

| Status | Orders |
| --- | --- |
| Cancelled | 2 |
| Completed | 7 |
| Pending | 3 |

## E07

E07 - GROUP BY multiple columns

Rows returned **7**.

| MonthStart | Status | Orders |
| --- | --- | --- |
| 2026-01-01 | Cancelled | 1 |
| 2026-01-01 | Completed | 2 |
| 2026-02-01 | Completed | 3 |
| 2026-02-01 | Pending | 1 |
| 2026-03-01 | Cancelled | 1 |
| 2026-04-01 | Completed | 2 |
| 2026-04-01 | Pending | 2 |

## E08

E08 - HAVING

Rows returned **1**.

| Region | Revenue |
| --- | --- |
| West | 340.00 |

## E09

E09 - WHERE vs HAVING

Rows returned **2**.

| Region | CompletedOrders |
| --- | --- |
| East | 3 |
| West | 3 |

## E10

E10 - CASE WHEN

Rows returned **12**.

| OrderID | RevenueTreatment |
| --- | --- |
| 101 | Recognised |
| 102 | Recognised |
| 103 | Excluded |
| 104 | Recognised |
| 105 | Recognised |
| 106 | Recognised |
| 107 | Excluded |
| 108 | Excluded |
| 109 | Recognised |
| 110 | Recognised |
| 111 | Excluded |
| 112 | Excluded |

## E11

E11 - Conditional aggregation

Rows returned **1**.

| TotalOrders | CompletedOrders |
| --- | --- |
| 12 | 7 |

## E12

E12 - NULL handling

Rows returned **1**.

| MissingDiscounts | TotalDiscount |
| --- | --- |
| 9 | 30.00 |

## E13

E13 - Date-based aggregation

Rows returned **3**.

| MonthStart | Revenue |
| --- | --- |
| 2026-01-01 | 145.00 |
| 2026-02-01 | 220.00 |
| 2026-04-01 | 290.00 |

## E14

E14 - Revenue and KPI calculations

Rows returned **1**.

| Revenue | CompletedOrders | AOV |
| --- | --- | --- |
| 655.00 | 7 | 93.57 |

## E15

E15 - ROLLUP

Rows returned **4**.

| RegionLabel | Revenue |
| --- | --- |
| Unknown | 20.00 |
| East | 295.00 |
| West | 340.00 |
| All regions | 655.00 |

## E16

E16 - GROUPING SETS

Rows returned **7**.

| MonthStart | RegionLabel | Revenue |
| --- | --- | --- |
| 2026-01-01 | All regions | 145.00 |
| 2026-02-01 | All regions | 220.00 |
| 2026-04-01 | All regions | 290.00 |
| NULL | Unknown | 20.00 |
| NULL | East | 295.00 |
| NULL | West | 340.00 |
| NULL | All regions | 655.00 |

## P01

P01

Rows returned **1**.

| TotalOrders |
| --- |
| 12 |

## P02

P02

Rows returned **1**.

| IdentifiedOrders |
| --- |
| 11 |

## P03

P03

Rows returned **1**.

| KnownCustomers |
| --- |
| 4 |

## P04

P04

Rows returned **1**.

| Lines |
| --- |
| 16 |

## P05

P05

Rows returned **1**.

| Units |
| --- |
| 3 |

## P06

P06

Rows returned **1**.

| MeanLineNet |
| --- |
| 32.50 |

## P07

P07

Rows returned **1**.

| MinQty | MaxQty |
| --- | --- |
| 1 | 3 |

## P08

P08

Rows returned **3**.

| Status | Orders |
| --- | --- |
| Cancelled | 2 |
| Completed | 7 |
| Pending | 3 |

## P09

P09

Rows returned **1**.

| MissingDiscounts |
| --- |
| 9 |

## P10

P10

Rows returned **1**.

| JanuaryOrders |
| --- |
| 3 |

## P11

P11

Rows returned **5**.

| Region | Status | Orders |
| --- | --- | --- |
| NULL | Completed | 1 |
| East | Cancelled | 2 |
| East | Completed | 3 |
| West | Completed | 3 |
| West | Pending | 3 |

## P12

P12

Rows returned **2**.

| Status | Orders |
| --- | --- |
| Completed | 7 |
| Pending | 3 |

## P13

P13

Rows returned **1**.

| Region | Revenue |
| --- | --- |
| West | 340.00 |

## P14

P14

Rows returned **2**.

| Bucket | Orders |
| --- | --- |
| High | 2 |
| Standard | 5 |

## P15

P15

Rows returned **1**.

| Pending | Cancelled |
| --- | --- |
| 3 | 2 |

## P16

P16

Rows returned **1**.

| SuppliedAverage | AllLinesAverage |
| --- | --- |
| 4.29 | 1.88 |

## P17

P17

Rows returned **7**.

| MonthStart | Region | Orders | Revenue |
| --- | --- | --- | --- |
| 2026-01-01 | East | 1 | 65.00 |
| 2026-01-01 | West | 1 | 80.00 |
| 2026-02-01 | NULL | 1 | 20.00 |
| 2026-02-01 | East | 1 | 150.00 |
| 2026-02-01 | West | 1 | 50.00 |
| 2026-04-01 | East | 1 | 80.00 |
| 2026-04-01 | West | 1 | 210.00 |

## P18

P18

Rows returned **12**.

| MonthStart | Status | AllMonths | AllStatuses | Orders |
| --- | --- | --- | --- | --- |
| 2026-01-01 | Cancelled | 0 | 0 | 1 |
| 2026-01-01 | Completed | 0 | 0 | 2 |
| 2026-01-01 | NULL | 0 | 1 | 3 |
| 2026-02-01 | Completed | 0 | 0 | 3 |
| 2026-02-01 | Pending | 0 | 0 | 1 |
| 2026-02-01 | NULL | 0 | 1 | 4 |
| 2026-03-01 | Cancelled | 0 | 0 | 1 |
| 2026-03-01 | NULL | 0 | 1 | 1 |
| 2026-04-01 | Completed | 0 | 0 | 2 |
| 2026-04-01 | Pending | 0 | 0 | 2 |
| 2026-04-01 | NULL | 0 | 1 | 4 |
| NULL | NULL | 1 | 1 | 12 |

## P19

P19

Rows returned **8**.

| CustomerID | Region | AllCustomers | AllRegions | Revenue |
| --- | --- | --- | --- | --- |
| NULL | NULL | 0 | 1 | 20.00 |
| 1 | NULL | 0 | 1 | 215.00 |
| 2 | NULL | 0 | 1 | 290.00 |
| 3 | NULL | 0 | 1 | 130.00 |
| NULL | NULL | 1 | 0 | 20.00 |
| NULL | East | 1 | 0 | 295.00 |
| NULL | West | 1 | 0 | 340.00 |
| NULL | NULL | 1 | 1 | 655.00 |

## P20

P20

Rows returned **1**.

| LineID | ExcessCopies |
| --- | --- |
| 5 | 1 |

## P21

P21

Rows returned **5**.

| MonthStart | TotalOrders | CompletedOrders | Revenue | AOV |
| --- | --- | --- | --- | --- |
| 2026-01-01 | 3 | 2 | 145.00 | 72.50 |
| 2026-02-01 | 4 | 3 | 220.00 | 73.33 |
| 2026-03-01 | 1 | 0 | 0.00 | NULL |
| 2026-04-01 | 4 | 2 | 290.00 | 145.00 |
| 2026-05-01 | 0 | 0 | 0.00 | NULL |

## P22

P22

Rows returned **2**.

| Category | Revenue |
| --- | --- |
| Home | 350.00 |
| Outdoors | 305.00 |

## P23

P23

Rows returned **2**.

| ProductName | Units | Revenue |
| --- | --- | --- |
| Shelf | 3 | 230.00 |
| Daypack | 3 | 170.00 |

## P24

P24

Rows returned **3**.

| CustomerID | Orders | Spend |
| --- | --- | --- |
| 2 | 2 | 290.00 |
| 1 | 2 | 215.00 |
| 3 | 2 | 130.00 |

## P25

P25

Rows returned **3**.

| RegionLabel | Orders | Revenue |
| --- | --- | --- |
| West | 3 | 340.00 |
| East | 3 | 295.00 |
| Unknown | 1 | 20.00 |

## P26

P26

Rows returned **5**.

| MonthStart | Revenue | PreviousRevenue | GrowthPct |
| --- | --- | --- | --- |
| 2026-01-01 | 145.00 | NULL | NULL |
| 2026-02-01 | 220.00 | 145.00 | 51.72 |
| 2026-03-01 | 0.00 | 220.00 | -100.00 |
| 2026-04-01 | 290.00 | 0.00 | NULL |
| 2026-05-01 | 0.00 | 290.00 | -100.00 |

## P27

P27

Rows returned **3**.

| Status | Orders | OrdersWithDetail | KnownValue |
| --- | --- | --- | --- |
| Cancelled | 2 | 2 | 120.00 |
| Completed | 7 | 7 | 655.00 |
| Pending | 3 | 2 | 100.00 |

## P28

P28

Rows returned **1**.

| OrderID | Status |
| --- | --- |
| 111 | Pending |

## P29

P29

Rows returned **1**.

| LineRevenue | HeaderRevenue | Difference |
| --- | --- | --- |
| 655.00 | 655.00 | 0.00 |

## P30

P30

Rows returned **1**.

| UnknownRevenue | UnknownPct |
| --- | --- |
| 20.00 | 3.05 |

## C01

C01 - Monthly scorecard

Rows returned **5**.

| MonthStart | TotalOrders | CompletedOrders | Revenue | AOV |
| --- | --- | --- | --- | --- |
| 2026-01-01 | 3 | 2 | 145.00 | 72.50 |
| 2026-02-01 | 4 | 3 | 220.00 | 73.33 |
| 2026-03-01 | 1 | 0 | 0.00 | NULL |
| 2026-04-01 | 4 | 2 | 290.00 | 145.00 |
| 2026-05-01 | 0 | 0 | 0.00 | NULL |

## C02

C02 - Category sales

Rows returned **2**.

| Category | Revenue |
| --- | --- |
| Home | 350.00 |
| Outdoors | 305.00 |

## C03

C03 - Product performance

Rows returned **4**.

| ProductName | Units | Revenue |
| --- | --- | --- |
| Shelf | 3 | 230.00 |
| Daypack | 3 | 170.00 |
| Insulated Bottle | 7 | 135.00 |
| Desk Lamp | 5 | 120.00 |

## C04

C04 - Customer spending

Rows returned **4**.

| CustomerID | Orders | Revenue |
| --- | --- | --- |
| 2 | 2 | 290.00 |
| 1 | 2 | 215.00 |
| 3 | 2 | 130.00 |
| NULL | 1 | 20.00 |

## C05

C05 - Regional performance

Rows returned **3**.

| RegionLabel | Orders | Revenue |
| --- | --- | --- |
| West | 3 | 340.00 |
| East | 3 | 295.00 |
| Unknown | 1 | 20.00 |

## C06

C06 - Monthly growth

Rows returned **5**.

| MonthStart | Revenue | PreviousRevenue | GrowthPct |
| --- | --- | --- | --- |
| 2026-01-01 | 145.00 | NULL | NULL |
| 2026-02-01 | 220.00 | 145.00 | 51.72 |
| 2026-03-01 | 0.00 | 220.00 | -100.00 |
| 2026-04-01 | 290.00 | 0.00 | NULL |
| 2026-05-01 | 0.00 | 290.00 | -100.00 |

## C07

C07 - Data quality and reconciliation

Rows returned **1**.

| ImportedRows | ReplayRows | CanonicalLines | OrdersWithoutLines | CompletedWithoutLines | CompletedWithoutCustomer | CompletedWithoutRegion | MissingDiscounts | LineRevenue | OrderRevenue |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 17 | 1 | 16 | 1 | 0 | 1 | 1 | 9 | 655.00 | 655.00 |

## V01

V01 - Retail data and reconciliation

Rows returned **1**.

| DataAndReconciliation |
| --- |
| PASS |

## V02

V02 - Monthly boundaries, zero sales and zero baseline

Rows returned **1**.

| MonthlyEdges |
| --- |
| PASS |
