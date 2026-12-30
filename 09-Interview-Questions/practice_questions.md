# Day 8 independent exercises

Run [Day 7 setup](../08-Business-Case-Studies/setup.sql) first. Each exercise starts from the original sample tables and can be attempted in any order. Monetary amounts in result columns are euro cents unless a percentage is requested.

## 01. Audit a dashboard label

Return `channel`, `status`, and `order_count` for December orders of any status. Sort by channel then status. Explain aloud why reporting only the channel would hide part of the grouping.

## 02. Keep orders with no refund

Return `order_id` and `refund_events` for orders 102, 109, and 110 through December. Sort by order ID. Count zero when no refund qualifies.

## 03. Audit equal-value sales lines

For orders 101, 106, and 109 together, return `line_count`, `sales_cents`, and `distinct_price_cents`. The second column sums units times price. The third sums distinct unit prices. Explain why the two amounts differ.

## 04. Build a December cash coverage metric

Return `channel` and `capture_pct` for fulfilled December orders. Divide total captures by total sales and round the percentage to two decimals. Sort by channel.

## 05. Find customers without fulfilled Web orders

Return sorted `customer_id` values for distinct known customers with at least one order of any status but no fulfilled Web order.

## 06. Explain guest order counts

Return `channel`, `all_orders`, `identified_orders`, and `known_customers` for fulfilled orders. Count all rows, rows with a customer ID, and distinct customer IDs respectively. Sort by channel.
