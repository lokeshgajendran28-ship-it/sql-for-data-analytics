import { day8ReferenceQueries } from './day8-reference.js';

export const day8Topics = [
  [
    "d8-example-01",
    "Day 8 · Spot duplicate category labels",
    "Grouping by both channel and status creates one row per combination. Show both labels so each total can be understood.",
    "SELECT channel, status, COUNT(*) AS order_count\nFROM case_orders\nGROUP BY channel, status\nORDER BY channel, status"
  ],
  [
    "d8-example-02",
    "Day 8 · Explain a phantom payment count",
    "A left join produces one placeholder row for order 110. COUNT(*) counts it, but COUNT(event_id) only counts real payment events.",
    "SELECT o.order_id, COUNT(*) AS joined_rows, COUNT(p.event_id) AS capture_events\nFROM case_orders AS o\nLEFT JOIN case_payments AS p ON p.order_id = o.order_id AND p.event_type = 'Capture'\nWHERE o.order_id IN (101, 110)\nGROUP BY o.order_id\nORDER BY o.order_id"
  ],
  [
    "d8-example-03",
    "Day 8 · Show what a misplaced filter hides",
    "A WHERE filter on the payment side removes the unmatched order. Put the capture filter in ON to keep unpaid orders in the report.",
    "SELECT 'Filter in ON' AS filter_position, COUNT(DISTINCT o.order_id) AS orders_seen\nFROM case_orders AS o\nLEFT JOIN case_payments AS p ON p.order_id = o.order_id AND p.event_type = 'Capture'\nUNION ALL\nSELECT 'Filter in WHERE', COUNT(DISTINCT o.order_id)\nFROM case_orders AS o\nLEFT JOIN case_payments AS p ON p.order_id = o.order_id\nWHERE p.event_type = 'Capture'\nORDER BY filter_position"
  ],
  [
    "d8-example-04",
    "Day 8 · Explain why SUM DISTINCT drops sales",
    "The 5000-cent capture on order 108 and the 5000-cent capture total on order 101 are separate orders. DISTINCT keeps only one of those amounts.",
    "SELECT COUNT(*) AS orders_counted, SUM(captured_cents) AS correct_cents,\n       SUM(DISTINCT captured_cents) AS distinct_amount_cents\nFROM case_facts WHERE order_id IN (101, 108)"
  ],
  [
    "d8-example-05",
    "Day 8 · Choose the denominator for a capture rate",
    "Use the ratio of totals for the share of sales value captured. The average of order rates gives every order equal weight and answers a different question.",
    "SELECT ROUND(100.0 * SUM(captured_cents) / NULLIF(SUM(sales_cents), 0), 2) AS value_coverage_pct,\n       ROUND(AVG(100.0 * captured_cents / NULLIF(sales_cents, 0)), 2) AS average_order_pct\nFROM case_facts WHERE order_id IN (106, 108)"
  ],
  [
    "d8-example-06",
    "Day 8 · Separate zero activity from an undefined rate",
    "There are no fulfilled orders on the selected date. COUNT returns zero, SUM returns NULL, and no sales exist to define a coverage rate.",
    "SELECT COUNT(*) AS fulfilled_orders, SUM(sales_cents) AS raw_sales_cents,\n       COALESCE(SUM(sales_cents), 0) AS display_sales_cents,\n       ROUND(100.0 * SUM(captured_cents) / NULLIF(SUM(sales_cents), 0), 2) AS capture_pct\nFROM case_facts WHERE status = 'Fulfilled' AND order_day = '2026-12-05'"
  ],
  [
    "d8-example-07",
    "Day 8 · Explain a NULL trap in customer exclusion",
    "A guest NULL in a NOT IN list makes nonmatching comparisons unknown. A correlated NOT EXISTS finds known customers with no Store orders.",
    "SELECT 'NOT EXISTS' AS method, COUNT(DISTINCT o.customer_id) AS customer_count\nFROM case_orders AS o WHERE o.customer_id IS NOT NULL AND NOT EXISTS (\n    SELECT 1 FROM case_orders AS s WHERE s.channel = 'Store' AND s.customer_id = o.customer_id\n)\nUNION ALL\nSELECT 'NOT IN', COUNT(DISTINCT o.customer_id)\nFROM case_orders AS o WHERE o.customer_id NOT IN (\n    SELECT customer_id FROM case_orders WHERE channel = 'Store'\n)\nORDER BY method"
  ],
  [
    "d8-example-08",
    "Day 8 · Explain why daily unique customers cannot be added",
    "Someone can order on several days. Count once at the period level for unique reach and once per day for daily activity.",
    "WITH daily AS (\n    SELECT order_day, COUNT(DISTINCT customer_id) AS customers\n    FROM case_facts WHERE status = 'Fulfilled'\n    GROUP BY order_day\n)\nSELECT (SELECT SUM(customers) FROM daily) AS customer_days,\n       COUNT(DISTINCT customer_id) AS unique_customers\nFROM case_facts WHERE status = 'Fulfilled'"
  ]
];

const prompts = [
  [
    "d8-practice-01",
    "Beginner",
    "Day 8 · Audit a dashboard label",
    "Return channel, status, and order_count for December orders of any status. Sort by channel then status. Explain aloud why reporting only the channel would hide part of the grouping."
  ],
  [
    "d8-practice-02",
    "Beginner",
    "Day 8 · Keep orders with no refund",
    "Return order_id and refund_events for orders 102, 109, and 110 through December. Sort by order ID. Count zero when no refund qualifies."
  ],
  [
    "d8-practice-03",
    "Intermediate",
    "Day 8 · Audit equal-value sales lines",
    "For orders 101, 106, and 109 together, return line_count, sales_cents, and distinct_price_cents. The second column sums units times price. The third sums distinct unit prices. Explain why the two amounts differ."
  ],
  [
    "d8-practice-04",
    "Intermediate",
    "Day 8 · Build a December cash coverage metric",
    "Return channel and capture_pct for fulfilled December orders. Divide total captures by total sales and round the percentage to two decimals. Sort by channel."
  ],
  [
    "d8-practice-05",
    "Intermediate",
    "Day 8 · Find customers without fulfilled Web orders",
    "Return sorted customer_id values for distinct known customers with at least one order of any status but no fulfilled Web order."
  ],
  [
    "d8-practice-06",
    "Intermediate",
    "Day 8 · Explain guest order counts",
    "Return channel, all_orders, identified_orders, and known_customers for fulfilled orders. Count all rows, rows with a customer ID, and distinct customer IDs respectively. Sort by channel."
  ]
];

export const day8Challenges = prompts.map(([id, level, title, prompt]) => [
  id, level, title, prompt, '-- Write your Day 8 query here.', day8ReferenceQueries[id]
]);

export const day8Flashcards = [
  [
    "What do you check when a label appears twice?",
    "Check every field in GROUP BY. The report may group by a second field that is missing from the output."
  ],
  [
    "Why can COUNT(*) show one for an order without a capture?",
    "A left join keeps the order with empty payment fields. COUNT(*) counts that row. Counting the payment ID gives zero."
  ],
  [
    "Why can moving a filter from ON to WHERE change a left join?",
    "ON controls which right-side rows match. WHERE can remove the unmatched rows after the join."
  ],
  [
    "Why is SUM(DISTINCT amount) risky after a join?",
    "It removes equal amounts even when they belong to separate sales. Fix the extra rows using the business key."
  ],
  [
    "When is a ratio of sums appropriate?",
    "Use it for the share of total value, such as captured euros divided by sales euros. Larger orders contribute more to both totals."
  ],
  [
    "What is the difference between zero and NULL in a rate?",
    "Zero can mean there were eligible sales and no captures. NULL can mean there were no eligible sales, so the rate is undefined."
  ],
  [
    "What happens when a NOT IN list contains NULL?",
    "For values with no known match, SQL cannot confirm that they differ from every value. WHERE drops those unknown results."
  ],
  [
    "Why can daily unique customer counts exceed the monthly unique count when added?",
    "A customer can shop on multiple days. Count distinct customer IDs across the full month to measure monthly reach."
  ],
  [
    "How would you check whether a report excludes an unpaid order?",
    "Trace one known unpaid order from the base table through each join and filter. The first step where it disappears points to the problem."
  ],
  [
    "What should you say before explaining a KPI change?",
    "State the period, row grain, numerator, and denominator. Then describe the result and an edge case you checked."
  ]
];
