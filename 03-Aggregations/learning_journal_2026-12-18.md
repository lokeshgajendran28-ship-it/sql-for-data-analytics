# SQL learning journal · 18 December 2026

**Day 3 · Aggregations, Business Reporting and KPI Analysis**

The guided work used Harbour Home & Trail, a fictional Irish retailer. The reporting question was how much the retailer earned from completed orders between January and May and whether the same revenue total held up across reports.

## What the exercises demonstrated

The 30 worked exercises progressed from counting rows and calculating totals to grouped reporting, conditional KPIs and subtotals. One order can have several product lines, so order metrics come from one row per order and product metrics come from the line data. The date exercises use a reporting calendar so months with no sales still appear. The subtotal exercises use `GROUPING` to distinguish a missing region from an all-regions total.

## Monthly scorecard

The query counts order headers from the calendar join. Only completed orders contribute to revenue and average order value (AOV). `NULLIF` leaves AOV undefined when there are no completed orders.

```sql
SELECT m.MonthStart, COUNT(f.OrderID) AS TotalOrders,
       COUNT(CASE WHEN f.Status = 'Completed' THEN 1 END) AS CompletedOrders,
       CAST(COALESCE(SUM(CASE WHEN f.Status = 'Completed' THEN f.OrderNet END), 0) AS decimal(14,2)) AS Revenue,
       CAST(SUM(CASE WHEN f.Status = 'Completed' THEN f.OrderNet END) /
            NULLIF(COUNT(CASE WHEN f.Status = 'Completed' THEN 1 END), 0) AS decimal(14,2)) AS AOV
FROM #months AS m
LEFT JOIN #facts AS f ON f.MonthStart = m.MonthStart
GROUP BY m.MonthStart ORDER BY m.MonthStart;
```

| MonthStart | TotalOrders | CompletedOrders | Revenue | AOV |
| --- | --- | --- | --- | --- |
| 2026-01-01 | 3 | 2 | 145.00 | 72.50 |
| 2026-02-01 | 4 | 3 | 220.00 | 73.33 |
| 2026-03-01 | 1 | 0 | 0.00 | NULL |
| 2026-04-01 | 4 | 2 | 290.00 | 145.00 |
| 2026-05-01 | 0 | 0 | 0.00 | NULL |

Across the five months, seven of 12 orders completed, generating **€655.00** at an overall AOV of **€93.57**. April led at **€290.00**. February revenue rose **51.72%** from January. March contained one cancelled order and no recognised revenue, so April has no usable growth baseline. May contained no orders. [Growth output](verified_outputs.md#c06)

## Category revenue

Category totals use canonical product lines joined to completed orders. This gives each category its share of a multi-category order.

```sql
SELECT s.Category, SUM(s.Net) AS Revenue
FROM #sales AS s JOIN #facts AS f ON f.OrderID = s.OrderID
WHERE f.Status = 'Completed'
GROUP BY s.Category ORDER BY Revenue DESC, s.Category;
```

| Category | Revenue |
| --- | --- |
| Home | 350.00 |
| Outdoors | 305.00 |

Home contributed **€350.00**, compared with **€305.00** for Outdoors. Shelf led product revenue with **€230.00**, while Insulated Bottle led unit volume with **seven units**. West led regional revenue at **€340.00**, and the unknown-region order accounted for **€20.00**. [Product output](verified_outputs.md#c03) · [Regional output](verified_outputs.md#c05)

## Validation and follow-up

SQL Server Express build **17.0.1000.7** ran **55 labelled batches** after two setup runs in one session. All 16 examples, 30 worked solutions and seven reports matched the saved output baseline. Both assertion batches passed. The line and order totals reconciled to **€655.00**. The feed contained one replay, one pending order without detail and one completed order without a customer ID or region. [Reconciliation output](verified_outputs.md#c07) · [Data assertions](verified_outputs.md#v01) · [Monthly assertions](verified_outputs.md#v02)

The independent assessment and 30-minute speaking practice are pending learner completion. [Independent assessment](final_assessment.md) · [Speaking practice](interview_questions.md#30-minute-english-communication-practice)

## Browser lab

The same retail sample now runs in SQLite through WebAssembly. The editor, ten starter topics, six challenges, monthly KPI chart, flashcards and knowledge check were tested in a desktop browser and at a 375-pixel viewport. Browser checks included query errors, empty and truncated results, resetting the editor, and retaining practice progress after reload. The SQL Server Express run remains the evidence for the T-SQL module. [Open the lab](https://lokeshgajendran28-ship-it.github.io/sql-for-data-analytics/)
