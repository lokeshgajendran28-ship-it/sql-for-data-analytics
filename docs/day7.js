import { day7ReferenceQueries } from './day7-reference.js';

export const day7Topics = [
  [
    "d7-example-01",
    "Day 7 · Check order grain",
    "Compare the row count with the distinct order count before trusting the order fact table.",
    "SELECT COUNT(*) AS fact_rows, COUNT(DISTINCT order_id) AS unique_orders FROM case_facts"
  ],
  [
    "d7-example-02",
    "Day 7 · Check split captures",
    "Count capture events per order through December. A split payment should still belong to one order.",
    "SELECT order_id, COUNT(*) AS capture_events, SUM(cents) AS captured_cents\nFROM case_payments WHERE event_type = 'Capture' AND event_day < '2027-01-01'\nGROUP BY order_id HAVING COUNT(*) > 1 ORDER BY order_id"
  ],
  [
    "d7-example-03",
    "Day 7 · Trace an order from sale to cash",
    "Show how order 101's two sales lines and two captures reconcile on a single row.",
    "SELECT order_id, sales_cents, captured_cents, refunded_cents,\n       captured_cents - refunded_cents AS net_cash_cents\nFROM case_facts WHERE order_id = 101"
  ],
  [
    "d7-example-04",
    "Day 7 · Report daily fulfilled sales",
    "Use order date for the commercial report and count each fulfilled order once.",
    "SELECT order_day, COUNT(*) AS fulfilled_orders, SUM(sales_cents) AS sales_cents\nFROM case_facts WHERE status = 'Fulfilled'\nGROUP BY order_day ORDER BY order_day"
  ],
  [
    "d7-example-05",
    "Day 7 · Report daily net cash",
    "Use the payment event date for the cash report. Authorizations contribute no cash.",
    "SELECT event_day,\n       SUM(CASE WHEN event_type = 'Capture' THEN cents ELSE -cents END) AS net_cash_cents\nFROM case_payments\nWHERE event_type IN ('Capture', 'Refund') AND event_day < '2027-01-01'\nGROUP BY event_day ORDER BY event_day"
  ],
  [
    "d7-example-06",
    "Day 7 · Compare December sales and cash",
    "Put two December measures side by side. Cash includes late collections and refunds for earlier orders.",
    "SELECT\n    (SELECT SUM(sales_cents) FROM case_facts\n     WHERE status = 'Fulfilled' AND order_day >= '2026-12-01' AND order_day < '2027-01-01') AS sales_cents,\n    (SELECT SUM(CASE WHEN event_type = 'Capture' THEN cents ELSE -cents END) FROM case_payments\n     WHERE event_type IN ('Capture', 'Refund') AND event_day >= '2026-12-01' AND event_day < '2027-01-01') AS cash_cents"
  ],
  [
    "d7-example-07",
    "Day 7 · Find unpaid and underpaid fulfilled orders",
    "Compare gross captures with fulfilled sales. Refunds have their own explanation and should be reviewed separately.",
    "SELECT order_id, sales_cents, captured_cents,\n       sales_cents - captured_cents AS capture_shortfall_cents\nFROM case_facts WHERE status = 'Fulfilled' AND captured_cents < sales_cents\nORDER BY order_id"
  ],
  [
    "d7-example-08",
    "Day 7 · Find refunds on fulfilled orders",
    "Give support a list of fulfilled orders with refunds through December so they can check return reasons.",
    "SELECT order_id, captured_cents, refunded_cents\nFROM case_facts WHERE status = 'Fulfilled' AND refunded_cents > 0 ORDER BY order_id"
  ],
  [
    "d7-example-09",
    "Day 7 · Check cancelled order cash",
    "A cancelled order should have no retained cash after its refund. Show the balance for review.",
    "SELECT order_id, captured_cents, refunded_cents,\n       captured_cents - refunded_cents AS retained_cents\nFROM case_facts WHERE status = 'Cancelled' ORDER BY order_id"
  ],
  [
    "d7-example-10",
    "Day 7 · Route unmatched payment events",
    "Send payment events with no order to a matching queue. Keep them in the cash ledger.",
    "SELECT p.event_id, p.order_id, p.cents\nFROM case_payments AS p LEFT JOIN case_orders AS o ON o.order_id = p.order_id\nWHERE o.order_id IS NULL AND p.event_day < '2027-01-01' ORDER BY p.event_id"
  ],
  [
    "d7-example-11",
    "Day 7 · Break down category contribution",
    "Use line values for category reporting. One order can contribute to more than one category.",
    "SELECT l.category, SUM(l.units) AS units, SUM(l.units * l.unit_cents) AS sales_cents\nFROM case_lines AS l JOIN case_orders AS o ON o.order_id = l.order_id\nWHERE o.status = 'Fulfilled' GROUP BY l.category ORDER BY l.category"
  ],
  [
    "d7-example-12",
    "Day 7 · Separate guest and known sales",
    "Keep guest sales in the commercial report while making customer coverage visible.",
    "SELECT CASE WHEN customer_id IS NULL THEN 'Guest' ELSE 'Known' END AS customer_group,\n       COUNT(*) AS orders, SUM(sales_cents) AS sales_cents\nFROM case_facts WHERE status = 'Fulfilled'\nGROUP BY CASE WHEN customer_id IS NULL THEN 'Guest' ELSE 'Known' END ORDER BY customer_group"
  ],
  [
    "d7-example-13",
    "Day 7 · Identify returning December customers",
    "A known customer who ordered in December and had a November fulfilled order is returning within this sample.",
    "SELECT DISTINCT d.customer_id FROM case_facts AS d\nWHERE d.customer_id IS NOT NULL AND d.status = 'Fulfilled'\n  AND d.order_day >= '2026-12-01' AND d.order_day < '2027-01-01'\n  AND EXISTS (SELECT 1 FROM case_facts AS n WHERE n.customer_id = d.customer_id\n      AND n.status = 'Fulfilled' AND n.order_day < '2026-12-01') ORDER BY d.customer_id"
  ],
  [
    "d7-example-14",
    "Day 7 · Compare channel capture coverage",
    "Divide captured cents by sales cents for fulfilled orders. A channel can exceed 100 percent if it overcollects.",
    "SELECT channel, SUM(captured_cents) AS captured_cents, SUM(sales_cents) AS sales_cents,\n       ROUND(100.0 * SUM(captured_cents) / NULLIF(SUM(sales_cents), 0), 2) AS capture_pct\nFROM case_facts WHERE status = 'Fulfilled' GROUP BY channel ORDER BY channel"
  ],
  [
    "d7-example-15",
    "Day 7 · Reconcile the cash ledger",
    "Match order-level net cash to the payment ledger by adding events that have no matching order.",
    "WITH unmatched AS (\n    SELECT SUM(CASE WHEN p.event_type = 'Capture' THEN p.cents ELSE -p.cents END) AS net_cents\n    FROM case_payments AS p LEFT JOIN case_orders AS o ON o.order_id = p.order_id\n    WHERE o.order_id IS NULL AND p.event_type IN ('Capture', 'Refund') AND p.event_day < '2027-01-01'\n), matched AS (\n    SELECT SUM(captured_cents - refunded_cents) AS net_cents FROM case_facts\n)\nSELECT matched.net_cents AS matched_cents, COALESCE(unmatched.net_cents, 0) AS unmatched_cents,\n       matched.net_cents + COALESCE(unmatched.net_cents, 0) AS reconciled_cents\nFROM matched CROSS JOIN unmatched"
  ]
];

const prompts = [
  [
    "d7-practice-01",
    "Beginner",
    "Day 7 · Count December sales by channel",
    "Return channel, fulfilled_orders and sales_cents for fulfilled December orders. Sort by channel."
  ],
  [
    "d7-practice-02",
    "Beginner",
    "Day 7 · Find overcaptured orders",
    "Return order_id and excess_cents for fulfilled orders with captures above their sales amount. Sort by order ID."
  ],
  [
    "d7-practice-03",
    "Beginner",
    "Day 7 · List authorization-only pending orders",
    "Return order_id for pending orders with an authorization through December and zero captured cents. Sort by order ID."
  ],
  [
    "d7-practice-04",
    "Intermediate",
    "Day 7 · Find late captures",
    "Return order_id and December late_capture_cents for November orders paid in December. Sum December capture events only and sort by order ID."
  ],
  [
    "d7-practice-05",
    "Intermediate",
    "Day 7 · List post-close refunds",
    "Return order_id and refund_cents for refunds dated January 2027 on orders placed before January. Group and sort by order ID."
  ],
  [
    "d7-practice-06",
    "Intermediate",
    "Day 7 · Find repeat December buyers",
    "Return customer_id and fulfilled_orders for known customers with at least two fulfilled December orders. Sort by customer ID."
  ],
  [
    "d7-practice-07",
    "Intermediate",
    "Day 7 · Find mixed-category baskets",
    "Return order_id and category_count for fulfilled orders spanning more than one category. Sort by order ID."
  ],
  [
    "d7-practice-08",
    "Intermediate",
    "Day 7 · Measure missing customer coverage",
    "Return guest_orders and guest_sales_cents for fulfilled December orders without a customer ID."
  ],
  [
    "d7-practice-09",
    "Intermediate",
    "Day 7 · Report refund destinations",
    "Return status and refund_cents by order status for matched refunds posted during December. Sort by status."
  ],
  [
    "d7-practice-10",
    "Intermediate",
    "Day 7 · Classify capture exceptions",
    "Return order_id and capture_issue for fulfilled orders where captures differ from sales. Use Unpaid for zero capture, Short for positive capture below sales and Excess for capture above sales. Sort by order ID."
  ]
];

export const day7Challenges = prompts.map(([id, level, title, prompt]) => [
  id, level, title, prompt, '-- Write your Day 7 query here.', day7ReferenceQueries[id]
]);

export const day7Flashcards = [
  [
    "Why aggregate lines and payment events before joining them?",
    "Two lines joined to two payment events create four rows. Summing each source at order level first keeps both totals accurate."
  ],
  [
    "When should you use order date and payment date?",
    "Use order date for order activity and payment date for cash movement. The two dates can fall in different months."
  ],
  [
    "Why can authorized payments be left out of cash totals?",
    "An authorization reserves funds. The capture records collected funds."
  ],
  [
    "How should refunds appear in a cash report?",
    "Subtract refunds from cash on the date they post. Retain the original capture so both events can be traced."
  ],
  [
    "Why publish both gross captures and net cash?",
    "Gross captures show how much was collected. Net cash shows what remains after refunds."
  ],
  [
    "How do you handle a matched order with no payments?",
    "Keep the order through a left join and show zero captured cents. A fulfilled order with zero capture goes to the review queue."
  ],
  [
    "Where do payment events without an order belong?",
    "Keep them in ledger totals and list them as unmatched. They still move cash while the matching team investigates."
  ],
  [
    "How should guest orders affect a customer report?",
    "Count guest orders in sales totals. Keep them out of unique customer counts because there is no stable customer ID."
  ],
  [
    "Can category order counts be added together?",
    "An order can contain several categories, so adding their counts can count the same order more than once."
  ],
  [
    "Why label a report with its cutoff?",
    "Late captures and refunds can change what you see. An explicit cutoff makes the report reproducible."
  ]
];
