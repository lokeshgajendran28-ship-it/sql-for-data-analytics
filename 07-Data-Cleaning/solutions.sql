-- 1. Return ingest ID and raw channel for missing or whitespace-only channels. Order by ingest ID.
SELECT ingest_id, channel_raw FROM #raw_payments WHERE NULLIF(TRIM(channel_raw), '') IS NULL ORDER BY ingest_id;
GO

-- 2. Return ingest ID and original customer text for deliveries whose normalized ID is C01. Order by ingest ID.
SELECT ingest_id, customer_raw FROM #raw_payments WHERE UPPER(TRIM(customer_raw)) = 'C01' ORDER BY ingest_id;
GO

-- 3. Return ingest ID and normalized status for each delivery. Sort by ingest ID.
SELECT ingest_id, LOWER(TRIM(status_raw)) AS normalized_status FROM #raw_payments ORDER BY ingest_id;
GO

-- 4. List attempt ID and amount for nonpositive amounts. Order by attempt ID.
SELECT attempt_id, amount FROM #clean_payments WHERE amount <= 0 ORDER BY attempt_id;
GO

-- 5. List attempt ID and currency for non-EUR attempts. Order by attempt ID.
SELECT attempt_id, currency FROM #clean_payments WHERE currency <> 'EUR' ORDER BY attempt_id;
GO

-- 6. Return attempt ID and event day for eligible pending activity. Order by attempt ID.
SELECT attempt_id, event_day FROM #clean_payments WHERE quality_status = 'eligible' AND status = 'pending' ORDER BY attempt_id;
GO

-- 7. List attempt ID and channel for guest attempts. Order by attempt ID.
SELECT attempt_id, channel FROM #clean_payments WHERE customer_id IS NULL ORDER BY attempt_id;
GO

-- 8. Return sorted distinct normalized channels.
SELECT DISTINCT channel FROM #clean_payments ORDER BY channel;
GO

-- 9. List attempt ID and amount for eligible amounts of at least €90. Sort by amount descending, then ID.
SELECT attempt_id, amount FROM #clean_payments WHERE quality_status = 'eligible' AND amount >= 90 ORDER BY amount DESC, attempt_id;
GO

-- 10. Return one row with the smallest and largest eligible amount, in that order.
SELECT MIN(amount) AS minimum_amount, MAX(amount) AS maximum_amount FROM #clean_payments WHERE quality_status = 'eligible';
GO

-- 11. Count attempts per quality status. Return status and count ordered by status.
SELECT quality_status, COUNT(*) AS attempts FROM #clean_payments GROUP BY quality_status ORDER BY quality_status;
GO

-- 12. Return each replay key, first ingestion ID and last ingestion ID. Order by key.
SELECT attempt_id, MIN(ingest_id) AS first_id, MAX(ingest_id) AS last_id FROM #raw_payments GROUP BY attempt_id HAVING COUNT(*) > 1 ORDER BY attempt_id;
GO

-- 13. Count eligible approved attempts per event day. Return day and count in day order.
SELECT event_day, COUNT(*) AS approvals FROM #clean_payments WHERE quality_status = 'eligible' AND status = 'approved' GROUP BY event_day ORDER BY event_day;
GO

-- 14. Return channel and approved EUR volume by channel. Sort by channel.
SELECT channel, SUM(amount) AS approved_eur FROM #clean_payments WHERE quality_status = 'eligible' AND status = 'approved' GROUP BY channel ORDER BY channel;
GO

-- 15. Return identified customer IDs and their distinct eligible transaction counts where the count is at least two. Sort by ID.
SELECT customer_id, COUNT(DISTINCT transaction_id) AS transactions FROM #clean_payments WHERE quality_status = 'eligible' AND customer_id IS NOT NULL GROUP BY customer_id HAVING COUNT(DISTINCT transaction_id) >= 2 ORDER BY customer_id;
GO

-- 16. Return status and total requested eligible EUR for each status. Sort by status.
SELECT status, SUM(amount) AS requested_eur FROM #clean_payments WHERE quality_status = 'eligible' GROUP BY status ORDER BY status;
GO

-- 17. Return channel and average approved eligible EUR amount rounded to two decimals. Sort by channel.
SELECT channel, ROUND(AVG(amount), 2) AS avg_approved_eur FROM #clean_payments WHERE quality_status = 'eligible' AND status = 'approved' GROUP BY channel ORDER BY channel;
GO

-- 18. Return each event day containing exclusions and its excluded attempt count. Sort by day.
SELECT event_day, COUNT(*) AS exclusions FROM #clean_payments WHERE quality_status <> 'eligible' GROUP BY event_day ORDER BY event_day;
GO

-- 19. Find EUR attempts that were approved but have an unusable amount. Return attempt ID and quality status in ID order.
SELECT attempt_id, quality_status FROM #clean_payments WHERE currency = 'EUR' AND status = 'approved' AND quality_status IN ('missing_amount', 'invalid_amount', 'nonpositive_amount') ORDER BY attempt_id;
GO

-- 20. Return channel, eligible decline count and eligible declined requested EUR. Sort by channel.
SELECT channel, COUNT(*) AS declines, SUM(amount) AS declined_eur FROM #clean_payments WHERE quality_status = 'eligible' AND status = 'declined' GROUP BY channel ORDER BY channel;
GO

-- 21. Return transaction ID and decided attempt count for eligible transactions with both an approval and a decline. Sort by ID.
SELECT transaction_id, COUNT(*) AS decided_attempts FROM #clean_payments WHERE quality_status = 'eligible' AND status IN ('approved', 'declined') GROUP BY transaction_id HAVING COUNT(DISTINCT status) = 2 ORDER BY transaction_id;
GO

-- 22. Return identified customers with at least two distinct approved eligible transactions. Return ID and count, ordered by ID.
SELECT customer_id, COUNT(DISTINCT transaction_id) AS approved_transactions FROM #clean_payments WHERE quality_status = 'eligible' AND status = 'approved' AND customer_id IS NOT NULL GROUP BY customer_id HAVING COUNT(DISTINCT transaction_id) >= 2 ORDER BY customer_id;
GO

-- 23. Return the percentage of raw deliveries removed as replays, rounded to two decimals.
SELECT ROUND(100.0 * (COUNT(*) - COUNT(DISTINCT attempt_id)) / NULLIF(COUNT(*), 0), 2) AS replay_pct FROM #raw_payments;
GO

-- 24. Return day, approved eligible EUR volume, and running approved volume for days containing eligible approvals. Sort by day.
WITH daily AS (SELECT event_day, SUM(amount) AS approved_eur FROM #clean_payments WHERE quality_status = 'eligible' AND status = 'approved' GROUP BY event_day)
SELECT event_day, approved_eur, SUM(approved_eur) OVER (ORDER BY event_day ROWS UNBOUNDED PRECEDING) AS running_eur FROM daily ORDER BY event_day;
GO

-- 25. Rank known customers by eligible approved volume with DENSE_RANK. Return ID, volume and rank in rank then ID order.
WITH totals AS (SELECT customer_id, SUM(amount) AS approved_eur FROM #clean_payments WHERE quality_status = 'eligible' AND status = 'approved' AND customer_id IS NOT NULL GROUP BY customer_id)
SELECT customer_id, approved_eur, DENSE_RANK() OVER (ORDER BY approved_eur DESC) AS volume_rank FROM totals ORDER BY volume_rank, customer_id;
GO

-- 26. Return each channel with eligible attempts and its approval percentage among decided attempts. Preserve NULL if a channel has no decisions. Sort by channel.
SELECT channel, ROUND(100.0 * SUM(CASE WHEN status = 'approved' THEN 1 ELSE 0 END) / NULLIF(SUM(CASE WHEN status IN ('approved', 'declined') THEN 1 ELSE 0 END), 0), 2) AS approval_pct FROM #clean_payments WHERE quality_status = 'eligible' GROUP BY channel ORDER BY channel;
GO

-- 27. Find transactions with eligible declines and no eligible approvals. Return sorted transaction IDs.
SELECT transaction_id FROM #clean_payments WHERE quality_status = 'eligible' GROUP BY transaction_id HAVING SUM(CASE WHEN status = 'declined' THEN 1 ELSE 0 END) > 0 AND SUM(CASE WHEN status = 'approved' THEN 1 ELSE 0 END) = 0 ORDER BY transaction_id;
GO

-- 28. Return known-identity EUR volume, guest EUR volume and guest share rounded to two decimals, using eligible approvals.
WITH amounts AS (SELECT SUM(CASE WHEN customer_id IS NOT NULL THEN amount ELSE 0 END) AS known_eur, SUM(CASE WHEN customer_id IS NULL THEN amount ELSE 0 END) AS guest_eur FROM #clean_payments WHERE quality_status = 'eligible' AND status = 'approved')
SELECT known_eur, guest_eur, ROUND(100.0 * guest_eur / NULLIF(known_eur + guest_eur, 0), 2) AS guest_pct FROM amounts;
GO

-- 29. Return the count of eligible approved attempts beyond the first per transaction, a flag for possible double counting.
WITH approved AS (SELECT transaction_id, COUNT(*) AS approvals FROM #clean_payments WHERE quality_status = 'eligible' AND status = 'approved' GROUP BY transaction_id)
SELECT COALESCE(SUM(approvals - 1), 0) AS additional_approvals FROM approved;
GO

-- 30. Reconcile canonical eligible attempts into approved, declined, pending and unknown counts. Return those four counts followed by the residual.
WITH totals AS (SELECT COUNT(*) AS eligible, SUM(CASE WHEN status = 'approved' THEN 1 ELSE 0 END) AS approvals, SUM(CASE WHEN status = 'declined' THEN 1 ELSE 0 END) AS declines, SUM(CASE WHEN status = 'pending' THEN 1 ELSE 0 END) AS pending, SUM(CASE WHEN status = 'unknown' THEN 1 ELSE 0 END) AS unknown_status FROM #clean_payments WHERE quality_status = 'eligible')
SELECT approvals, declines, pending, unknown_status, eligible - approvals - declines - pending - unknown_status AS residual FROM totals;
GO
