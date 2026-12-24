-- Synthetic Irish merchant payment feed. One raw row per ingestion event.
CREATE TABLE raw_payments (
    ingest_id INT PRIMARY KEY,
    attempt_id VARCHAR(12) NOT NULL,
    transaction_id VARCHAR(12) NOT NULL,
    customer_raw VARCHAR(20),
    channel_raw VARCHAR(20),
    status_raw VARCHAR(20),
    amount_raw VARCHAR(20),
    currency_raw VARCHAR(10),
    event_day CHAR(10) NOT NULL
);

INSERT INTO raw_payments VALUES
    (1, 'A01', 'T01', ' c01 ', ' Web ', ' Approved ', '120.00', 'eur', '2026-12-01'),
    (2, 'A02', 'T02', 'C02', 'web', 'declined', '80.00', 'EUR', '2026-12-01'),
    (3, 'A03', 'T02', 'C02', 'WEB', 'approved', '80.00', 'EUR', '2026-12-01'),
    (4, 'A04', 'T03', 'C01', ' POS ', 'approved', '45.00', 'EUR', '2026-12-02'),
    (5, 'A05', 'T04', 'C03', 'pos', 'declined', '60.00', 'EUR', '2026-12-02'),
    (6, 'A06', 'T05', '   ', 'web', 'approved', '25.00', 'EUR', '2026-12-02'),
    (7, 'A07', 'T06', 'C04', 'web', 'approved', 'bad', 'EUR', '2026-12-03'),
    (8, 'A08', 'T07', 'C03', 'pos', 'approved', '90.00', 'EUR', '2026-12-03'),
    (9, 'A09', 'T08', 'C05', 'web', 'declined', '50.00', 'EUR', '2026-12-03'),
    (10, 'A10', 'T09', 'C02', 'pos', 'approved', '110.00', 'EUR', '2026-12-04'),
    (11, 'A11', 'T10', 'C04', 'web', 'approved', '30.00', 'GBP', '2026-12-04'),
    (12, 'A12', 'T11', 'C05', 'web', 'pending', '70.00', 'EUR', '2026-12-04'),
    (13, 'A13', 'T12', 'C05', NULL, 'approved', '55.00', 'EUR', '2026-12-05'),
    (14, 'A01', 'T01', ' c01 ', ' Web ', ' Approved ', '120.00', 'eur', '2026-12-01'),
    (15, 'A14', 'T13', 'C03', 'pos', 'approved', '-5.00', 'EUR', '2026-12-05'),
    (16, 'A15', 'T14', 'C02', 'web', 'approved', '  ', 'EUR', '2026-12-05'),
    (17, 'A16', 'T15', 'C05', 'pos', ' ok ', '35.00', 'EUR', '2026-12-05'),
    (18, 'A17', 'T16', 'C04', 'web', 'declined', '40.00', 'EUR', '2026-12-05');

CREATE VIEW clean_payments AS
WITH ranked AS (
    SELECT *, ROW_NUMBER() OVER (PARTITION BY attempt_id ORDER BY ingest_id) AS replay_rank
    FROM raw_payments
), normalized AS (
    SELECT attempt_id, transaction_id, event_day,
           NULLIF(UPPER(TRIM(customer_raw)), '') AS customer_id,
           CASE LOWER(TRIM(channel_raw))
               WHEN 'web' THEN 'web' WHEN 'pos' THEN 'pos' ELSE 'unknown'
           END AS channel,
           CASE LOWER(TRIM(status_raw))
               WHEN 'approved' THEN 'approved' WHEN 'ok' THEN 'approved'
               WHEN 'declined' THEN 'declined' WHEN 'pending' THEN 'pending'
               ELSE 'unknown'
           END AS status,
           NULLIF(UPPER(TRIM(currency_raw)), '') AS currency,
           NULLIF(TRIM(amount_raw), '') AS amount_text
    FROM ranked WHERE replay_rank = 1
), typed AS (
    SELECT *, CASE WHEN amount_text GLOB '[0-9]*' OR amount_text GLOB '-[0-9]*' THEN
               CASE WHEN LTRIM(amount_text, '-') NOT GLOB '*[^0-9.]*'
                          AND LENGTH(amount_text) - LENGTH(REPLACE(amount_text, '.', '')) <= 1
                    THEN ROUND(CAST(amount_text AS NUMERIC), 2) END
           END AS amount
    FROM normalized
)
SELECT attempt_id, transaction_id, event_day, customer_id, channel, status, currency, amount,
       CASE WHEN amount_text IS NULL THEN 'missing_amount'
            WHEN amount IS NULL THEN 'invalid_amount'
            WHEN amount <= 0 THEN 'nonpositive_amount'
            WHEN currency IS NULL OR currency <> 'EUR' THEN 'outside_eur'
            ELSE 'eligible'
       END AS quality_status
FROM typed;
