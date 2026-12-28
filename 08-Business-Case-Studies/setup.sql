SET NOCOUNT ON;
IF OBJECT_ID('tempdb..#case_facts') IS NOT NULL DROP TABLE #case_facts;
IF OBJECT_ID('tempdb..#case_payments') IS NOT NULL DROP TABLE #case_payments;
IF OBJECT_ID('tempdb..#case_lines') IS NOT NULL DROP TABLE #case_lines;
IF OBJECT_ID('tempdb..#case_orders') IS NOT NULL DROP TABLE #case_orders;

CREATE TABLE #case_orders (
    order_id int PRIMARY KEY,
    customer_id int,
    order_day char(10) NOT NULL,
    channel varchar(10) NOT NULL,
    status varchar(12) NOT NULL
);
CREATE TABLE #case_lines (
    line_id int PRIMARY KEY,
    order_id int NOT NULL,
    category varchar(12) NOT NULL,
    units int NOT NULL,
    unit_cents int NOT NULL
);
CREATE TABLE #case_payments (
    event_id int PRIMARY KEY,
    order_id int NOT NULL,
    event_day char(10) NOT NULL,
    event_type varchar(10) NOT NULL,
    cents int NOT NULL
);

INSERT INTO #case_orders VALUES
    (101, 1, '2026-11-29', 'Web', 'Fulfilled'),
    (102, 2, '2026-11-30', 'Store', 'Fulfilled'),
    (103, 1, '2026-12-01', 'Web', 'Fulfilled'),
    (104, NULL, '2026-12-01', 'Store', 'Fulfilled'),
    (105, 3, '2026-12-02', 'Web', 'Cancelled'),
    (106, 2, '2026-12-02', 'Web', 'Fulfilled'),
    (107, 3, '2026-12-03', 'Store', 'Pending'),
    (108, 4, '2026-12-03', 'Store', 'Fulfilled'),
    (109, 4, '2026-12-04', 'Web', 'Fulfilled'),
    (110, 5, '2026-12-04', 'Web', 'Fulfilled');

INSERT INTO #case_lines VALUES
    (1, 101, 'Home', 1, 3000), (2, 101, 'Outdoor', 2, 1000),
    (3, 102, 'Home', 2, 2000), (4, 103, 'Outdoor', 1, 6500),
    (5, 104, 'Home', 1, 2500), (6, 105, 'Home', 1, 3500),
    (7, 106, 'Outdoor', 2, 1500), (8, 107, 'Home', 1, 1800),
    (9, 108, 'Outdoor', 1, 4500), (10, 109, 'Home', 1, 4000),
    (11, 109, 'Outdoor', 1, 1500), (12, 110, 'Home', 1, 2200);

INSERT INTO #case_payments VALUES
    (1, 101, '2026-11-29', 'Capture', 2000),
    (2, 101, '2026-12-01', 'Capture', 3000),
    (3, 102, '2026-11-30', 'Capture', 4000),
    (4, 102, '2026-12-02', 'Refund', 1000),
    (5, 103, '2026-12-01', 'Capture', 6500),
    (6, 104, '2026-12-01', 'Capture', 2500),
    (7, 105, '2026-12-02', 'Capture', 3500),
    (8, 105, '2026-12-03', 'Refund', 3500),
    (9, 106, '2026-12-02', 'Capture', 2000),
    (10, 107, '2026-12-03', 'Authorize', 1800),
    (11, 108, '2026-12-03', 'Capture', 5000),
    (12, 109, '2026-12-04', 'Capture', 5500),
    (13, 109, '2027-01-02', 'Refund', 1500),
    (14, 999, '2026-12-04', 'Capture', 800);

CREATE TABLE #case_facts (
    order_id int PRIMARY KEY,
    customer_id int,
    order_day char(10) NOT NULL,
    channel varchar(10) NOT NULL,
    status varchar(12) NOT NULL,
    sales_cents int NOT NULL,
    captured_cents int NOT NULL,
    refunded_cents int NOT NULL
);

-- Aggregate each source to one row per order before joining.
WITH line_totals AS (
    SELECT order_id, SUM(units * unit_cents) AS sales_cents
    FROM #case_lines GROUP BY order_id
), payment_totals AS (
    SELECT order_id,
           SUM(CASE WHEN event_type = 'Capture' THEN cents ELSE 0 END) AS captured_cents,
           SUM(CASE WHEN event_type = 'Refund' THEN cents ELSE 0 END) AS refunded_cents
    FROM #case_payments
    WHERE event_day < '2027-01-01'
    GROUP BY order_id
)
INSERT INTO #case_facts
SELECT o.order_id, o.customer_id, o.order_day, o.channel, o.status,
       COALESCE(l.sales_cents, 0), COALESCE(p.captured_cents, 0), COALESCE(p.refunded_cents, 0)
FROM #case_orders AS o
LEFT JOIN line_totals AS l ON l.order_id = o.order_id
LEFT JOIN payment_totals AS p ON p.order_id = o.order_id;
