# Worked solutions

Run [setup.sql](setup.sql), then [solutions.sql](solutions.sql) in the same session. Each output link points to a captured result from SQL Server Express.

## P01

How many order headers arrived?

Count headers to avoid counting lines as orders.

[Query output](verified_outputs.md#p01).

## P02

How many headers have an identified customer?

COUNT of a nullable column skips missing values.

[Query output](verified_outputs.md#p02).

## P03

How many different known customers appear in the order feed?

Distinct counting ignores repeated customer IDs and NULL.

[Query output](verified_outputs.md#p03).

## P04

How many canonical lines are in the feed?

Use the cleaned line table after replay removal.

[Query output](verified_outputs.md#p04).

## P05

How many units are on order 101?

Filter to the order before summing quantities.

[Query output](verified_outputs.md#p05).

## P06

What is the average canonical line value on order 101?

Average line amounts only when the question specifies line value.

[Query output](verified_outputs.md#p06).

## P07

What are the smallest and largest canonical line quantities?

Use both endpoints to describe the range.

[Query output](verified_outputs.md#p07).

## P08

How many orders appear in each status?

Group by status and count the header rows.

[Query output](verified_outputs.md#p08).

## P09

How many canonical lines have no discount supplied?

IS NULL tests for an absent discount.

[Query output](verified_outputs.md#p09).

## P10

How many orders were placed in January 2026?

The half-open range includes all of January.

[Query output](verified_outputs.md#p10).

## P11

How many order headers appear per region and status?

Both grouping columns determine the output grain. SQL groups unknown regions together.

[Query output](verified_outputs.md#p11).

## P12

Which statuses have at least three orders?

Apply the threshold after the status groups are counted.

[Query output](verified_outputs.md#p12).

## P13

Which regions recorded sales above €300 on completed orders?

Filter eligible rows in WHERE and apply the target in HAVING.

[Query output](verified_outputs.md#p13).

## P14

Bucket completed orders as High when value is at least €100 and Standard otherwise. Count each bucket.

Define the label once and count it. The eligibility condition keeps unknown values out of the Standard bucket.

[Query output](verified_outputs.md#p14).

## P15

Return pending and cancelled counts side by side.

The implicit ELSE NULL makes each COUNT pick up only its own status.

[Query output](verified_outputs.md#p15).

## P16

Compare average discount among supplied discounts against the average when missing means zero.

The first denominator counts supplied values. The second counts every line.

[Query output](verified_outputs.md#p16).

## P17

List completed orders and revenue by month and region.

Month and region together define each result row.

[Query output](verified_outputs.md#p17).

## P18

Show order counts by month and status, month subtotals and the grand total.

ROLLUP follows the column hierarchy. The flags identify subtotal rows.

[Query output](verified_outputs.md#p18).

## P19

Return completed revenue by customer, by region and overall.

GROUPING SETS skips customer-region intersections. Grouping flags distinguish missing detail values from rollup values.

[Query output](verified_outputs.md#p19).

## P20

Find every replayed line key and the number of copies to remove.

Group by the source line key. Equal amounts on different line IDs are valid.

[Query output](verified_outputs.md#p20).

## P21

Finance needs monthly total orders, completed orders, revenue and AOV for January through May.

Start from the calendar and count header IDs. A zero denominator returns NULL AOV.

[Query output](verified_outputs.md#p21).

## P22

The merchandising lead wants recognised net revenue by category.

Use completed canonical lines because a single order may contain several categories.

[Query output](verified_outputs.md#p22).

## P23

Show the two highest-revenue products and their units sold.

Rank products by revenue and use product name as a deterministic secondary sort.

[Query output](verified_outputs.md#p23).

## P24

Show completed spending for each identified customer.

Order-level totals avoid counting a customer order more than once.

[Query output](verified_outputs.md#p24).

## P25

Show regional completed order counts and recognised revenue, including unknown region.

Retain the unknown bucket so the regional report reconciles to the total.

[Query output](verified_outputs.md#p25).

## P26

Produce month-over-month revenue growth, including inactive months.

Use the previous calendar row for the baseline and guard against division by zero.

[Query output](verified_outputs.md#p26).

## P27

Show total order pipeline value by status using known line detail.

Report detail coverage alongside totals. Pending and cancelled values stay separate from recognised revenue.

[Query output](verified_outputs.md#p27).

## P28

Which orders are missing lines, and what are their statuses?

Zero joined line IDs means there is no reported detail.

[Query output](verified_outputs.md#p28).

## P29

Reconcile completed line revenue to completed order revenue.

Aggregate separately at each grain before comparing totals.

[Query output](verified_outputs.md#p29).

## P30

What share of recognised revenue came from orders missing a customer ID?

Divide the unknown-customer revenue by all recognised revenue, including the unknown bucket.

[Query output](verified_outputs.md#p30).
