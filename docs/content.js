import { day6Topics, day6Challenges, day6Flashcards, day6Quiz } from './day6.js';
import { day8Topics, day8Challenges, day8Flashcards } from './day8.js';
import { day7Topics, day7Challenges, day7Flashcards } from './day7.js';
import { day5Topics, day5Challenges, day5Flashcards } from './day5.js';

const monthly = `SELECT m.month_start, COUNT(f.order_id) AS orders,
       COUNT(CASE WHEN f.status = 'Completed' THEN 1 END) AS completed,
       ROUND(COALESCE(SUM(CASE WHEN f.status = 'Completed' THEN f.order_net END), 0), 2) AS revenue,
       ROUND(AVG(CASE WHEN f.status = 'Completed' THEN f.order_net END), 2) AS aov
FROM months AS m
LEFT JOIN order_facts AS f ON f.month_start = m.month_start
GROUP BY m.month_start
ORDER BY m.month_start`;

const orders = `SELECT status, COUNT(*) AS orders
FROM orders
GROUP BY status
ORDER BY orders DESC, status`;

const joins = `SELECT o.order_id, o.status, COUNT(s.line_id) AS lines
FROM orders AS o
LEFT JOIN sales AS s ON s.order_id = o.order_id
GROUP BY o.order_id, o.status
ORDER BY o.order_id`;

const category = `SELECT s.category, ROUND(SUM(s.net), 2) AS revenue
FROM sales AS s
JOIN orders AS o ON o.order_id = s.order_id
WHERE o.status = 'Completed'
GROUP BY s.category
ORDER BY revenue DESC, s.category`;

const having = `SELECT region, COUNT(*) AS completed
FROM orders
WHERE status = 'Completed'
GROUP BY region
HAVING COUNT(*) >= 3
ORDER BY region`;

const conditional = `SELECT COUNT(*) AS orders,
       SUM(CASE WHEN status = 'Completed' THEN 1 ELSE 0 END) AS completed
FROM orders`;

const nulls = `SELECT COUNT(*) - COUNT(discount) AS missing_discounts,
       ROUND(AVG(discount), 2) AS supplied_average,
       ROUND(AVG(COALESCE(discount, 0)), 2) AS all_line_average
FROM sales`;

const growth = `WITH monthly AS (
  ${monthly.replaceAll('\n', '\n  ')}
), previous AS (
  SELECT month_start, revenue,
         LAG(revenue) OVER (ORDER BY month_start) AS prior_revenue
  FROM monthly
)
SELECT month_start, revenue, prior_revenue,
       ROUND(100.0 * (revenue - prior_revenue) / NULLIF(prior_revenue, 0), 2) AS growth_pct
FROM previous
ORDER BY month_start`;

const replays = `SELECT line_id, COUNT(*) - 1 AS extra_copies
FROM imports
GROUP BY line_id
HAVING COUNT(*) > 1
ORDER BY line_id`;

const subtotals = `SELECT COALESCE(region, 'Unknown') AS region_label,
       ROUND(SUM(order_net), 2) AS revenue
FROM order_facts
WHERE status = 'Completed'
GROUP BY region
UNION ALL
SELECT 'All regions', ROUND(SUM(order_net), 2)
FROM order_facts
WHERE status = 'Completed'
ORDER BY region_label`;

const reconcile = `WITH totals AS (
  SELECT
    (SELECT SUM(s.net) FROM sales AS s
     JOIN orders AS o ON o.order_id = s.order_id
     WHERE o.status = 'Completed') AS line_revenue,
    (SELECT SUM(order_net) FROM order_facts
     WHERE status = 'Completed') AS order_revenue
)
SELECT ROUND(line_revenue, 2) AS line_revenue,
       ROUND(order_revenue, 2) AS order_revenue,
       ROUND(line_revenue - order_revenue, 2) AS difference
FROM totals`;

export const topics = [
  ['monthly', 'Monthly KPIs', 'Start with the calendar so zero-order months stay visible.', monthly],
  ['orders', 'Counts and grouping', 'Count order headers once and group by order status.', orders],
  ['joins', 'Joins and reporting grain', 'Keep orders with no detail using a left join.', joins],
  ['category', 'Revenue by category', 'Group completed line revenue by product category.', category],
  ['having', 'WHERE and HAVING', 'Filter completed orders first, then apply a minimum group size.', having],
  ['case', 'Conditional aggregation', 'Calculate total and completed counts in the same query.', conditional],
  ['nulls', 'NULL handling', 'Compare the average of recorded discounts with the average when missing means zero.', nulls],
  ['growth', 'Window functions', 'Use LAG to compare against the previous calendar month.', growth],
  ['replays', 'Replay detection', 'Count repeat imports by line ID, preserving legitimate equal-value sales.', replays],
  ['subtotals', 'SQLite subtotals', 'Use UNION ALL to combine regional rows and the total. SQL Server also supports ROLLUP.', subtotals]
];

export const challenges = [
  ['b-status', 'Beginner', 'Count orders by status',
    'Return status and order count, ordered by order count descending and status ascending.',
    'SELECT status\nFROM orders', orders],
  ['b-completed', 'Beginner', 'Count completed orders',
    'Return one row with two columns: total orders and completed orders, in that order.',
    'SELECT COUNT(*) AS orders\nFROM orders', conditional],
  ['i-category', 'Intermediate', 'Find the leading category',
    'Return all categories and completed revenue in euro, sorted by revenue descending and category ascending.',
    'SELECT s.category\nFROM sales AS s', category],
  ['i-region', 'Intermediate', 'Qualify regions by volume',
    'Return region and completed order count for regions with at least three completed orders. Sort by region.',
    'SELECT region\nFROM orders', having],
  ['a-growth', 'Advanced', 'Explain monthly growth',
    'Return month start, revenue, previous-month revenue and growth percentage, in month order. Include all months and leave growth NULL when the baseline is missing or zero.',
    '-- Start with a monthly revenue CTE.\nSELECT month_start FROM months', growth],
  ['a-recon', 'Advanced', 'Reconcile two reporting grains',
    'Return one row with completed line revenue, completed order revenue and the difference, in that order. Use euro values rounded to two decimals.',
    '-- Calculate the two revenue totals separately.\nSELECT * FROM order_facts', reconcile]
];

export const flashcards = [
  ['When do you use HAVING instead of WHERE?', 'WHERE chooses the detail rows before grouping. HAVING applies a condition to the grouped result.'],
  ['How do you calculate average order value?', 'I divide completed net revenue by the completed order count. I use one row per order and keep the result NULL when there are no completed orders.'],
  ['Why can a join inflate revenue?', 'An order total repeats for every joined line. I sum order totals at order grain or sum line revenue at line grain.'],
  ['Why can SUM(DISTINCT amount) give the wrong result for replays?', 'Two legitimate lines can have the same amount. I deduplicate using the source line ID.'],
  ['How do you explain a NULL growth rate?', 'The previous month is absent or has zero revenue. There is no valid denominator for a percentage.'],
  ['How do you tell a real NULL region from a SQL Server subtotal?', 'I use GROUPING. It returns 1 for an aggregated region and 0 for a detail-level value, including an unknown region.']
];

export const quiz = [
  ['Which expression counts orders that have a customer ID?',
    ['COUNT(*)', 'COUNT(customer_id)', 'SUM(customer_id)'], 1, 'COUNT(column) skips SQL NULLs.'],
  ['Which clause keeps groups with at least three completed orders?',
    ['HAVING COUNT(*) >= 3', 'WHERE COUNT(*) >= 3', 'ORDER BY COUNT(*)'], 0, 'HAVING applies the threshold after grouping.'],
  ['What is AOV for a month with no completed orders?',
    ['€0.00', 'That month’s total revenue', 'NULL'], 2, 'The denominator is zero, so average order value is undefined.'],
  ['Which field identifies a replay in this dataset?',
    ['line_id', 'net', 'category'], 0, 'The training feed defines replays as repeated line IDs.'],
  ['Which syntax is specific to the companion SQL Server examples?',
    ['CASE WHEN', 'ROLLUP', 'JOIN'], 1, 'The SQLite lab combines different subtotal levels with UNION ALL.']
];
topics.push(...day5Topics);
challenges.push(...day5Challenges);
flashcards.push(...day5Flashcards, ...day6Flashcards);
topics.push(...day6Topics);
challenges.push(...day6Challenges);
quiz.push(...day6Quiz);
topics.push(...day7Topics);
challenges.push(...day7Challenges);
flashcards.push(...day7Flashcards);
topics.push(...day8Topics);
challenges.push(...day8Challenges);
flashcards.push(...day8Flashcards);
