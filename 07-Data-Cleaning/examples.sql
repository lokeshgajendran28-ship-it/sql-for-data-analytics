-- 1. Profile the raw feed
-- Count physical rows and compare with distinct attempt IDs to detect delivery replays.
SELECT COUNT(*) AS raw_rows, COUNT(DISTINCT attempt_id) AS distinct_attempts
FROM #raw_payments;
GO

-- 2. Find replay keys
-- Group by the processor attempt key. A repeat can be a replay even when the amount is legitimate.
SELECT attempt_id, COUNT(*) AS delivered_rows FROM #raw_payments
GROUP BY attempt_id HAVING COUNT(*) > 1 ORDER BY attempt_id;
GO

-- 3. Make the replay decision visible
-- ROW_NUMBER chooses the first delivery using the unique ingestion ID as a tie-breaker.
SELECT ingest_id, attempt_id,
       ROW_NUMBER() OVER (PARTITION BY attempt_id ORDER BY ingest_id) AS delivery_position
FROM #raw_payments ORDER BY attempt_id, ingest_id;
GO

-- 4. Convert blanks to NULL
-- TRIM removes padding. NULLIF then converts empty values into missing IDs.
SELECT ingest_id, NULLIF(UPPER(TRIM(customer_raw)), '') AS customer_id
FROM #raw_payments ORDER BY ingest_id;
GO

-- 5. Profile normalized categories
-- Inspect categories after case and whitespace normalization to find aliases worth mapping.
SELECT LOWER(TRIM(status_raw)) AS normalized_status, COUNT(*) AS deliveries
FROM #raw_payments GROUP BY LOWER(TRIM(status_raw)) ORDER BY normalized_status;
GO

-- 6. Parse amount text safely
-- TRY_CONVERT yields NULL for malformed text. Remove blanks first because conversion rules can otherwise interpret blank text as zero.
SELECT ingest_id, TRY_CONVERT(decimal(12,2), NULLIF(TRIM(amount_raw), '')) AS parsed_amount
FROM #raw_payments ORDER BY ingest_id;
GO

-- 7. Preserve quality reasons
-- Review rejected and out-of-scope attempts with their amount and currency for follow-up.
SELECT attempt_id, amount, currency, quality_status FROM #clean_payments
WHERE quality_status <> 'eligible' ORDER BY attempt_id;
GO

-- 8. Measure missing identity
-- COUNT(customer_id) skips NULL. Subtracting from COUNT(*) measures anonymous attempts.
SELECT COUNT(*) - COUNT(customer_id) AS missing_customer_ids FROM #clean_payments;
GO

-- 9. Keep unknown channels visible
-- Group after standardizing labels so missing or unmapped channels stay visible in reporting.
SELECT channel, COUNT(*) AS attempts FROM #clean_payments GROUP BY channel ORDER BY channel;
GO

-- 10. Preserve multiple attempts
-- Group at transaction grain to find legitimate retries after ingestion replays are removed.
SELECT transaction_id, COUNT(*) AS attempts FROM #clean_payments
GROUP BY transaction_id HAVING COUNT(*) > 1 ORDER BY transaction_id;
GO

-- 11. Separate demand from decisions
-- Pending activity belongs in operational volume but is outside the decided-attempt denominator.
SELECT status, COUNT(*) AS attempts FROM #clean_payments
WHERE quality_status = 'eligible' GROUP BY status ORDER BY status;
GO

-- 12. Define approved payment volume
-- Add positive EUR amounts on eligible approved attempts. Approval alone does not establish settlement or revenue.
SELECT SUM(amount) AS approved_eur FROM #clean_payments
WHERE quality_status = 'eligible' AND status = 'approved';
GO

-- 13. Count active identified customers
-- DISTINCT removes repeated activity per customer. Anonymous payments are excluded from reach.
SELECT COUNT(DISTINCT customer_id) AS identified_approved_customers FROM #clean_payments
WHERE quality_status = 'eligible' AND status = 'approved';
GO

-- 14. Audit daily eligible volume
-- Aggregate by event day after cleaning so replays cannot inflate an ingestion spike.
SELECT event_day, COUNT(*) AS eligible_attempts FROM #clean_payments
WHERE quality_status = 'eligible' GROUP BY event_day ORDER BY event_day;
GO

-- 15. Check equal amounts independently
-- Look for equal values across different attempt IDs. Amount is not a deduplication key.
SELECT amount, COUNT(*) AS attempts FROM #clean_payments
WHERE quality_status = 'eligible' GROUP BY amount HAVING COUNT(*) > 1 ORDER BY amount;
GO
