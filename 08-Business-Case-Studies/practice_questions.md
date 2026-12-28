# Day 7 independent exercises

Run [setup.sql](setup.sql) in your SQL Server session. Each exercise can be attempted independently. Refer to the [case rules](case_study.md) for table grain, dates and amount conventions. Amounts in query results are euro cents.

## 01. Count December sales by channel

Return `channel`, `fulfilled_orders` and `sales_cents` for fulfilled December orders. Sort by channel.

## 02. Find overcaptured orders

Return `order_id` and `excess_cents` for fulfilled orders with captures above their sales amount. Sort by order ID.

## 03. List authorization-only pending orders

Return `order_id` for pending orders with an authorization through December and zero captured cents. Sort by order ID.

## 04. Find late captures

Return `order_id` and December `late_capture_cents` for November orders paid in December. Sum December capture events only and sort by order ID.

## 05. List post-close refunds

Return `order_id` and `refund_cents` for refunds dated January 2027 on orders placed before January. Group and sort by order ID.

## 06. Find repeat December buyers

Return `customer_id` and `fulfilled_orders` for known customers with at least two fulfilled December orders. Sort by customer ID.

## 07. Find mixed-category baskets

Return `order_id` and `category_count` for fulfilled orders spanning more than one category. Sort by order ID.

## 08. Measure missing customer coverage

Return `guest_orders` and `guest_sales_cents` for fulfilled December orders without a customer ID.

## 09. Report refund destinations

Return `status` and `refund_cents` by order status for matched refunds posted during December. Sort by status.

## 10. Classify capture exceptions

Return `order_id` and `capture_issue` for fulfilled orders where captures differ from sales. Use Unpaid for zero capture, Short for positive capture below sales and Excess for capture above sales. Sort by order ID.
