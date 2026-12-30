// Reference queries used by the browser grader.
export const day8ReferenceQueries = {
  "d8-practice-01": "SELECT channel, status, COUNT(*) AS order_count FROM case_orders\nWHERE order_day >= '2026-12-01' AND order_day < '2027-01-01'\nGROUP BY channel, status ORDER BY channel, status",
  "d8-practice-02": "SELECT o.order_id, COUNT(p.event_id) AS refund_events FROM case_orders AS o\nLEFT JOIN case_payments AS p ON p.order_id = o.order_id\n    AND p.event_type = 'Refund' AND p.event_day < '2027-01-01'\nWHERE o.order_id IN (102, 109, 110)\nGROUP BY o.order_id ORDER BY o.order_id",
  "d8-practice-03": "SELECT COUNT(*) AS line_count, SUM(units * unit_cents) AS sales_cents,\n       SUM(DISTINCT unit_cents) AS distinct_price_cents\nFROM case_lines WHERE order_id IN (101, 106, 109)",
  "d8-practice-04": "SELECT channel, ROUND(100.0 * SUM(captured_cents) / NULLIF(SUM(sales_cents), 0), 2) AS capture_pct\nFROM case_facts WHERE status = 'Fulfilled' AND order_day >= '2026-12-01' AND order_day < '2027-01-01'\nGROUP BY channel ORDER BY channel",
  "d8-practice-05": "SELECT DISTINCT o.customer_id FROM case_orders AS o\nWHERE o.customer_id IS NOT NULL AND NOT EXISTS (\n    SELECT 1 FROM case_orders AS w WHERE w.customer_id = o.customer_id AND w.channel = 'Web' AND w.status = 'Fulfilled'\n)\nORDER BY o.customer_id",
  "d8-practice-06": "SELECT channel, COUNT(*) AS all_orders, COUNT(customer_id) AS identified_orders,\n       COUNT(DISTINCT customer_id) AS known_customers\nFROM case_facts WHERE status = 'Fulfilled'\nGROUP BY channel ORDER BY channel"
};
