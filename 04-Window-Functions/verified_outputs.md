# SQL Server Express results

Engine build 17.0.1000.7 (Express Edition (64-bit)). Setup ran twice in one session.
Every labelled batch executed in full. Tables show all rows up to 12 and the first six otherwise.

## E01 · Show a company benchmark on each receipt

Rows returned **630**.

| SaleID | Revenue | CompanyRevenue |
| --- | --- | --- |
| 1011 | 45.00 | 40592.00 |
| 1013 | 36.00 | 40592.00 |
| 1014 | 28.00 | 40592.00 |
| 1015 | 36.00 | 40592.00 |
| 1017 | 8.00 | 40592.00 |
| 1018 | 16.00 | 40592.00 |

## E02 · Reset the benchmark by region

Rows returned **630**.

| SaleID | Region | Revenue | RegionRevenue |
| --- | --- | --- | --- |
| 1011 | East | 45.00 | 13752.00 |
| 1013 | East | 36.00 | 13752.00 |
| 1014 | East | 28.00 | 13752.00 |
| 1015 | East | 36.00 | 13752.00 |
| 1017 | East | 8.00 | 13752.00 |
| 1018 | East | 16.00 | 13752.00 |

## E03 · Sequence a customer's receipts

Rows returned **630**.

| CustomerID | SaleID | SaleDate | ReceiptNo |
| --- | --- | --- | --- |
| 1 | 1015 | 2025-01-01 | 1 |
| 1 | 1011 | 2025-01-04 | 2 |
| 1 | 1017 | 2025-01-07 | 3 |
| 1 | 1013 | 2025-01-10 | 4 |
| 1 | 1018 | 2025-01-10 | 5 |
| 1 | 1014 | 2025-01-13 | 6 |

## E04 · Compare ranking methods on tied receipts

Rows returned **7**.

| SaleID | Revenue | RowNo | CompetitionRank | PriceBand |
| --- | --- | --- | --- | --- |
| 1028 | 24.00 | 1 | 1 | 1 |
| 1058 | 24.00 | 2 | 1 | 1 |
| 1088 | 24.00 | 3 | 1 | 1 |
| 1018 | 16.00 | 4 | 4 | 2 |
| 1048 | 16.00 | 5 | 4 | 2 |
| 1068 | 8.00 | 6 | 6 | 3 |
| 1098 | 8.00 | 7 | 6 | 3 |

## E05 · Look backward and forward across calendar months

Rows returned **36**.

| MonthStart | Region | Revenue | PreviousRevenue | NextRevenue |
| --- | --- | --- | --- | --- |
| 2025-01-01 | East | 928.00 | NULL | 1070.00 |
| 2025-02-01 | East | 1070.00 | 928.00 | 912.00 |
| 2025-03-01 | East | 912.00 | 1070.00 | 1053.00 |
| 2025-04-01 | East | 1053.00 | 912.00 | 989.00 |
| 2025-05-01 | East | 989.00 | 1053.00 | 1114.00 |
| 2025-06-01 | East | 1114.00 | 989.00 | 854.00 |

## E06 · Split customers into spend quartiles

Rows returned **9**.

| CustomerID | Revenue | Quartile |
| --- | --- | --- |
| 1 | 4728.00 | 1 |
| 5 | 4728.00 | 1 |
| 8 | 4642.00 | 1 |
| 2 | 4598.00 | 2 |
| 3 | 4512.00 | 2 |
| 7 | 4512.00 | 3 |
| 9 | 4317.00 | 3 |
| 6 | 4305.00 | 4 |
| 4 | 4250.00 | 4 |

## E07 · Compare mean receipt value and discount coverage

Rows returned **630**.

| SaleID | Region | DiscountPct | MeanReceipt | Receipts | ReportedDiscounts |
| --- | --- | --- | --- | --- | --- |
| 1011 | East | 0.00 | 63.666666 | 216 | 189 |
| 1013 | East | NULL | 63.666666 | 216 | 189 |
| 1014 | East | 0.00 | 63.666666 | 216 | 189 |
| 1015 | East | 10.00 | 63.666666 | 216 | 189 |
| 1017 | East | 0.00 | 63.666666 | 216 | 189 |
| 1018 | East | 0.00 | 63.666666 | 216 | 189 |

## E08 · Compare first and last receipts per customer

Rows returned **630**.

| CustomerID | SaleID | FirstRevenue | LastRevenue |
| --- | --- | --- | --- |
| 1 | 1015 | 36.00 | 140.00 |
| 1 | 1011 | 36.00 | 140.00 |
| 1 | 1017 | 36.00 | 140.00 |
| 1 | 1013 | 36.00 | 140.00 |
| 1 | 1018 | 36.00 | 140.00 |
| 1 | 1014 | 36.00 | 140.00 |

## E09 · Compare physical rows with date peers

Rows returned **54**.

| SaleID | SaleDate | Revenue | RowTotal | DayTotal |
| --- | --- | --- | --- | --- |
| 1015 | 2025-01-01 | 36.00 | 36.00 | 252.00 |
| 1035 | 2025-01-01 | 18.00 | 54.00 | 252.00 |
| 1045 | 2025-01-01 | 36.00 | 90.00 | 252.00 |
| 1055 | 2025-01-01 | 54.00 | 144.00 | 252.00 |
| 1075 | 2025-01-01 | 36.00 | 180.00 | 252.00 |
| 1085 | 2025-01-01 | 54.00 | 234.00 | 252.00 |

## E10 · Compare grouped output with receipt-level output

Rows returned **3**.

| Region | RegionRevenue |
| --- | --- |
| East | 13752.00 |
| South | 13968.00 |
| West | 12872.00 |

## Q01 · Keep receipt detail beside the company average

Rows returned **630**.

| SaleID | Revenue | MeanReceipt |
| --- | --- | --- |
| 1011 | 45.00 | 64.431746 |
| 1013 | 36.00 | 64.431746 |
| 1014 | 28.00 | 64.431746 |
| 1015 | 36.00 | 64.431746 |
| 1017 | 8.00 | 64.431746 |
| 1018 | 16.00 | 64.431746 |

## Q02 · Show monthly revenue beside each receipt

Rows returned **630**.

| SaleID | MonthStart | Revenue | MonthRevenue |
| --- | --- | --- | --- |
| 1011 | 2025-01-01 | 45.00 | 2849.00 |
| 1013 | 2025-01-01 | 36.00 | 2849.00 |
| 1014 | 2025-01-01 | 28.00 | 2849.00 |
| 1015 | 2025-01-01 | 36.00 | 2849.00 |
| 1017 | 2025-01-01 | 8.00 | 2849.00 |
| 1018 | 2025-01-01 | 16.00 | 2849.00 |

## Q03 · Count receipts by category without collapsing rows

Rows returned **630**.

| SaleID | Category | Receipts |
| --- | --- | --- |
| 1013 | Accessories | 236 |
| 1014 | Accessories | 236 |
| 1015 | Accessories | 236 |
| 1023 | Accessories | 236 |
| 1024 | Accessories | 236 |
| 1033 | Accessories | 236 |

## Q04 · Check discount reporting by product

Rows returned **630**.

| ProductID | SaleID | DiscountPct | ReportedDiscounts |
| --- | --- | --- | --- |
| 1 | 1011 | 0.00 | 78 |
| 1 | 1031 | 0.00 | 78 |
| 1 | 1041 | 0.00 | 78 |
| 1 | 1051 | 0.00 | 78 |
| 1 | 1071 | 0.00 | 78 |
| 1 | 1081 | 0.00 | 78 |

## Q05 · Number receipts from newest to oldest in each region

Rows returned **630**.

| Region | SaleID | SaleDate | RecentNo |
| --- | --- | --- | --- |
| East | 12074 | 2025-12-13 | 1 |
| East | 12034 | 2025-12-13 | 2 |
| East | 12014 | 2025-12-13 | 3 |
| East | 12078 | 2025-12-10 | 4 |
| East | 12073 | 2025-12-10 | 5 |
| East | 12038 | 2025-12-10 | 6 |

## Q06 · Rank January receipts by quantity with gaps

Rows returned **54**.

| SaleID | Quantity | QuantityRank |
| --- | --- | --- |
| 1013 | 3 | 1 |
| 1022 | 3 | 1 |
| 1028 | 3 | 1 |
| 1031 | 3 | 1 |
| 1037 | 3 | 1 |
| 1046 | 3 | 1 |

## Q07 · Assign consecutive quantity bands to January receipts

Rows returned **54**.

| SaleID | Quantity | QuantityBand |
| --- | --- | --- |
| 1013 | 3 | 1 |
| 1022 | 3 | 1 |
| 1028 | 3 | 1 |
| 1031 | 3 | 1 |
| 1037 | 3 | 1 |
| 1046 | 3 | 1 |

## Q08 · Show each region's previous month revenue

Rows returned **36**.

| Region | MonthStart | Revenue | PriorRevenue |
| --- | --- | --- | --- |
| East | 2025-01-01 | 928.00 | NULL |
| East | 2025-02-01 | 1070.00 | 928.00 |
| East | 2025-03-01 | 912.00 | 1070.00 |
| East | 2025-04-01 | 1053.00 | 912.00 |
| East | 2025-05-01 | 989.00 | 1053.00 |
| East | 2025-06-01 | 1114.00 | 989.00 |

## Q09 · Show each region's following month revenue

Rows returned **36**.

| Region | MonthStart | Revenue | NextRevenue |
| --- | --- | --- | --- |
| East | 2025-01-01 | 928.00 | 1070.00 |
| East | 2025-02-01 | 1070.00 | 912.00 |
| East | 2025-03-01 | 912.00 | 1053.00 |
| East | 2025-04-01 | 1053.00 | 989.00 |
| East | 2025-05-01 | 989.00 | 1114.00 |
| East | 2025-06-01 | 1114.00 | 854.00 |

## Q10 · Compare each receipt with its category average

Rows returned **630**.

| Category | SaleID | Revenue | CategoryMean |
| --- | --- | --- | --- |
| Accessories | 1013 | 36.00 | 45.084745 |
| Accessories | 1014 | 28.00 | 45.084745 |
| Accessories | 1015 | 36.00 | 45.084745 |
| Accessories | 1023 | 12.00 | 45.084745 |
| Accessories | 1024 | 56.00 | 45.084745 |
| Accessories | 1033 | 24.00 | 45.084745 |

## Q11 · Build a regional year-to-date revenue series

Rows returned **36**.

| Region | MonthStart | Revenue | YtdRevenue |
| --- | --- | --- | --- |
| East | 2025-01-01 | 928.00 | 928.00 |
| East | 2025-02-01 | 1070.00 | 1998.00 |
| East | 2025-03-01 | 912.00 | 2910.00 |
| East | 2025-04-01 | 1053.00 | 3963.00 |
| East | 2025-05-01 | 989.00 | 4952.00 |
| East | 2025-06-01 | 1114.00 | 6066.00 |

## Q12 · Smooth each region's revenue over three months

Rows returned **36**.

| Region | MonthStart | Revenue | RollingThreeMonths |
| --- | --- | --- | --- |
| East | 2025-01-01 | 928.00 | 928.000000 |
| East | 2025-02-01 | 1070.00 | 999.000000 |
| East | 2025-03-01 | 912.00 | 970.000000 |
| East | 2025-04-01 | 1053.00 | 1011.666666 |
| East | 2025-05-01 | 989.00 | 984.666666 |
| East | 2025-06-01 | 1114.00 | 1052.000000 |

## Q13 · Find exactly two highest-value receipts per category

Rows returned **6**.

| Category | SaleID | Revenue | Position |
| --- | --- | --- | --- |
| Accessories | 11024 | 140.00 | 1 |
| Accessories | 11084 | 140.00 | 2 |
| Home Office | 11066 | 325.00 | 1 |
| Home Office | 11096 | 325.00 | 2 |
| Stationery | 11048 | 40.00 | 1 |
| Stationery | 11057 | 40.00 | 2 |

## Q14 · Find all receipts in the two highest distinct revenue bands per category

Rows returned **37**.

| Category | SaleID | Revenue | Band |
| --- | --- | --- | --- |
| Accessories | 11024 | 140.00 | 1 |
| Accessories | 11084 | 140.00 | 1 |
| Accessories | 12014 | 140.00 | 1 |
| Accessories | 12074 | 140.00 | 1 |
| Accessories | 11044 | 112.00 | 2 |
| Accessories | 11074 | 112.00 | 2 |

## Q15 · Identify replayed sale IDs and the import to discard

Rows returned **3**.

| SaleID | ImportID | ImportNo |
| --- | --- | --- |
| 1011 | 101011 | 2 |
| 1013 | 101013 | 2 |
| 1014 | 101014 | 2 |

## Q16 · Show the earliest recorded purchase date for each receipt's customer

Rows returned **630**.

| CustomerID | SaleID | FirstPurchase |
| --- | --- | --- |
| 1 | 1011 | 2025-01-01 |
| 1 | 1013 | 2025-01-01 |
| 1 | 1014 | 2025-01-01 |
| 1 | 1015 | 2025-01-01 |
| 1 | 1017 | 2025-01-01 |
| 1 | 1018 | 2025-01-01 |

## Q17 · Show the most recent product bought by each receipt's customer

Rows returned **630**.

| CustomerID | SaleID | LatestProduct |
| --- | --- | --- |
| 1 | 1011 | Wireless Mouse |
| 1 | 1013 | Wireless Mouse |
| 1 | 1014 | Wireless Mouse |
| 1 | 1015 | Wireless Mouse |
| 1 | 1017 | Wireless Mouse |
| 1 | 1018 | Wireless Mouse |

## Q18 · Create four prospecting tiers using lifetime units

Rows returned **9**.

| CustomerID | Units | Tier |
| --- | --- | --- |
| 1 | 168 | 1 |
| 2 | 168 | 1 |
| 3 | 168 | 1 |
| 5 | 168 | 2 |
| 7 | 168 | 2 |
| 8 | 168 | 3 |
| 9 | 157 | 3 |
| 4 | 156 | 4 |
| 6 | 155 | 4 |

## Q19 · Find the elapsed days until each customer's next purchase

Rows returned **630**.

| CustomerID | SaleID | SaleDate | DaysUntilNext |
| --- | --- | --- | --- |
| 1 | 1015 | 2025-01-01 | 3 |
| 1 | 1011 | 2025-01-04 | 3 |
| 1 | 1017 | 2025-01-07 | 3 |
| 1 | 1013 | 2025-01-10 | 0 |
| 1 | 1018 | 2025-01-10 | 3 |
| 1 | 1014 | 2025-01-13 | 22 |

## Q20 · Show each region's share of company monthly revenue

Rows returned **36**.

| MonthStart | Region | Revenue | SharePct |
| --- | --- | --- | --- |
| 2025-01-01 | East | 928.00 | 32.57 |
| 2025-01-01 | South | 930.00 | 32.64 |
| 2025-01-01 | West | 991.00 | 34.78 |
| 2025-02-01 | East | 1070.00 | 35.26 |
| 2025-02-01 | South | 966.00 | 31.83 |
| 2025-02-01 | West | 999.00 | 32.92 |

## Q21 · Report month-over-month revenue growth by region

Rows returned **36**.

| Region | MonthStart | Revenue | PriorRevenue | GrowthPct |
| --- | --- | --- | --- | --- |
| East | 2025-01-01 | 928.00 | NULL | NULL |
| East | 2025-02-01 | 1070.00 | 928.00 | 15.30 |
| East | 2025-03-01 | 912.00 | 1070.00 | -14.77 |
| East | 2025-04-01 | 1053.00 | 912.00 | 15.46 |
| East | 2025-05-01 | 989.00 | 1053.00 | -6.08 |
| East | 2025-06-01 | 1114.00 | 989.00 | 12.64 |

## Q22 · Create a three-month baseline that excludes the current month

Rows returned **27**.

| Region | MonthStart | Revenue | MeanPrior | Difference |
| --- | --- | --- | --- | --- |
| East | 2025-04-01 | 1053.00 | 970.000000 | 83.00 |
| East | 2025-05-01 | 989.00 | 1011.666666 | -22.67 |
| East | 2025-06-01 | 1114.00 | 984.666666 | 129.33 |
| East | 2025-07-01 | 854.00 | 1052.000000 | -198.00 |
| East | 2025-08-01 | 1033.00 | 985.666666 | 47.33 |
| East | 2025-09-01 | 1005.00 | 1000.333333 | 4.67 |

## Q23 · Find every top-performing region per month

Rows returned **12**.

| MonthStart | Region | Revenue |
| --- | --- | --- |
| 2025-01-01 | West | 991.00 |
| 2025-02-01 | East | 1070.00 |
| 2025-03-01 | South | 1139.00 |
| 2025-04-01 | East | 1053.00 |
| 2025-05-01 | South | 1010.00 |
| 2025-06-01 | East | 1114.00 |
| 2025-07-01 | West | 1133.00 |
| 2025-08-01 | South | 1071.00 |
| 2025-09-01 | East | 1005.00 |
| 2025-10-01 | East | 1158.00 |
| 2025-11-01 | South | 2166.00 |
| 2025-12-01 | East | 2026.00 |

## Q24 · Find the products that first bring cumulative category revenue to 80 percent

Rows returned **8**.

| Category | ProductID | Revenue | RunningRevenue | CategoryRevenue |
| --- | --- | --- | --- | --- |
| Accessories | 4 | 5096.00 | 5096.00 | 10640.00 |
| Accessories | 5 | 3348.00 | 8444.00 | 10640.00 |
| Accessories | 3 | 2196.00 | 10640.00 | 10640.00 |
| Home Office | 6 | 12025.00 | 12025.00 | 26992.00 |
| Home Office | 1 | 8235.00 | 20260.00 | 26992.00 |
| Home Office | 2 | 6732.00 | 26992.00 | 26992.00 |
| Stationery | 8 | 1488.00 | 1488.00 | 2960.00 |
| Stationery | 7 | 1472.00 | 2960.00 | 2960.00 |

## Q25 · Remove repeated imports from a scratch copy and reconcile revenue

Rows returned **1**.

| Removed | KeptRows | KeptRevenue | RevenueDifference |
| --- | --- | --- | --- |
| 3 | 630 | 40592.00 | 0.00 |

## Q26 · Create a customer reactivation list at year end

Rows returned **2**.

| CustomerID | CustomerName | SaleDate | DaysInactive |
| --- | --- | --- | --- |
| 4 | Priya Shah | 2025-12-10 | 21 |
| 8 | Eva Nolan | 2025-12-10 | 21 |

## Q27 · Track sales recovery following an inactive regional month

Rows returned **1**.

| Region | MonthStart | RecoveredRevenue |
| --- | --- | --- |
| West | 2025-05-01 | 921.00 |

## Q28 · Measure the change in each region's share between January and December

Rows returned **3**.

| Region | JanuarySharePct | DecemberSharePct | PercentagePointChange |
| --- | --- | --- | --- |
| East | 32.57 | 33.73 | 1.16 |
| South | 32.64 | 32.61 | -0.03 |
| West | 34.78 | 33.66 | -1.12 |

## Q29 · Audit stretches of consecutive calendar months with sales

Rows returned **4**.

| Region | FirstMonth | LastMonth | ActiveMonths |
| --- | --- | --- | --- |
| East | 2025-01-01 | 2025-12-01 | 12 |
| South | 2025-01-01 | 2025-12-01 | 12 |
| West | 2025-01-01 | 2025-03-01 | 3 |
| West | 2025-05-01 | 2025-12-01 | 8 |

## Q30 · Quantify each category's contribution to the October-to-November lift

Rows returned **3**.

| Category | RevenueChange | ShareOfLiftPct |
| --- | --- | --- |
| Home Office | 2089.00 | 68.60 |
| Accessories | 764.00 | 25.09 |
| Stationery | 192.00 | 6.31 |

## C01 · Reconcile the receipt feed

Rows returned **1**.

| ImportedRows | CleanReceipts | Units | Revenue |
| --- | --- | --- | --- |
| 633 | 630 | 1476 | 40592.00 |

## C02 · Read the company revenue trend

Rows returned **12**.

| MonthStart | Revenue | RollingMean | GrowthPct |
| --- | --- | --- | --- |
| 2025-01-01 | 2849.00 | 2849.000000 | NULL |
| 2025-02-01 | 3035.00 | 2942.000000 | 6.53 |
| 2025-03-01 | 3099.00 | 2994.333333 | 2.11 |
| 2025-04-01 | 2047.00 | 2727.000000 | -33.95 |
| 2025-05-01 | 2920.00 | 2688.666666 | 42.65 |
| 2025-06-01 | 2949.00 | 2638.666666 | 0.99 |
| 2025-07-01 | 3010.00 | 2959.666666 | 2.07 |
| 2025-08-01 | 3010.00 | 2989.666666 | 0.00 |
| 2025-09-01 | 2865.00 | 2961.666666 | -4.82 |
| 2025-10-01 | 2878.00 | 2917.666666 | 0.45 |
| 2025-11-01 | 5923.00 | 3888.666666 | 105.80 |
| 2025-12-01 | 6007.00 | 4936.000000 | 1.42 |

## C03 · Find category leaders for stock review

Rows returned **3**.

| Category | ProductName | Units | Revenue |
| --- | --- | --- | --- |
| Accessories | Wireless Mouse | 182 | 5096.00 |
| Home Office | Monitor Arm | 185 | 12025.00 |
| Stationery | Pen Set | 186 | 1488.00 |

## C04 · Compare annual regional contribution

Rows returned **3**.

| Region | Revenue | AnnualRank |
| --- | --- | --- |
| South | 13968.00 | 1 |
| East | 13752.00 | 2 |
| West | 12872.00 | 3 |

## V01 - Edge-case assertions

Rows returned **1**.

| EdgeCaseChecks |
| --- |
| PASS |
