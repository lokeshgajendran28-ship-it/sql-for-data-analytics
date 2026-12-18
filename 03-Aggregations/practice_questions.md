# Practice questions

Run `setup.sql` in the same SQL Server session. State the output grain before writing each query. Compare your work with [the explanations](worked_solutions.md) and [the query outputs](verified_outputs.md) after attempting the questions.

## Beginner

- **P01** How many order headers arrived?
- **P02** How many headers have an identified customer?
- **P03** How many different known customers appear in the order feed?
- **P04** How many canonical lines are in the feed?
- **P05** How many units are on order 101?
- **P06** What is the average canonical line value on order 101?
- **P07** What are the smallest and largest canonical line quantities?
- **P08** How many orders appear in each status?
- **P09** How many canonical lines have no discount supplied?
- **P10** How many orders were placed in January 2026?

## Intermediate

- **P11** How many order headers appear per region and status?
- **P12** Which statuses have at least three orders?
- **P13** Which regions recorded sales above €300 on completed orders?
- **P14** Bucket completed orders as High when value is at least €100 and Standard otherwise. Count each bucket.
- **P15** Return pending and cancelled counts side by side.
- **P16** Compare average discount among supplied discounts against the average when missing means zero.
- **P17** List completed orders and revenue by month and region.
- **P18** Show order counts by month and status, month subtotals and the grand total.
- **P19** Return completed revenue by customer, by region and overall.
- **P20** Find every replayed line key and the number of copies to remove.

## Business scenarios

- **P21** Finance needs monthly total orders, completed orders, revenue and AOV for January through May.
- **P22** The merchandising lead wants recognised net revenue by category.
- **P23** Show the two highest-revenue products and their units sold.
- **P24** Show completed spending for each identified customer.
- **P25** Show regional completed order counts and recognised revenue, including unknown region.
- **P26** Produce month-over-month revenue growth, including inactive months.
- **P27** Show total order pipeline value by status using known line detail.
- **P28** Which orders are missing lines, and what are their statuses?
- **P29** Reconcile completed line revenue to completed order revenue.
- **P30** What share of recognised revenue came from orders missing a customer ID?
