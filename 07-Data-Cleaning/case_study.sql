-- 1. Quality reconciliation
SELECT (SELECT COUNT(*) FROM #raw_payments) AS ingested_rows,
       COUNT(*) AS canonical_attempts,
       (SELECT COUNT(*) FROM #raw_payments) - COUNT(*) AS replay_rows,
       SUM(CASE WHEN quality_status <> 'eligible' THEN 1 ELSE 0 END) AS excluded_attempts,
       SUM(CASE WHEN quality_status = 'eligible' THEN 1 ELSE 0 END) AS eligible_attempts
FROM #clean_payments;
GO

-- 2. Attempt performance
SELECT COUNT(*) AS decided_attempts,
       SUM(CASE WHEN status = 'approved' THEN 1 ELSE 0 END) AS approvals,
       ROUND(100.0 * SUM(CASE WHEN status = 'approved' THEN 1 ELSE 0 END)
             / NULLIF(COUNT(*), 0), 2) AS approval_pct
FROM #clean_payments
WHERE quality_status = 'eligible' AND status IN ('approved', 'declined');
GO

-- 3. Channel performance
SELECT channel, COUNT(*) AS decided_attempts,
       SUM(CASE WHEN status = 'approved' THEN 1 ELSE 0 END) AS approvals,
       ROUND(100.0 * SUM(CASE WHEN status = 'approved' THEN 1 ELSE 0 END)
             / NULLIF(COUNT(*), 0), 2) AS approval_pct
FROM #clean_payments
WHERE quality_status = 'eligible' AND status IN ('approved', 'declined')
GROUP BY channel ORDER BY channel;
GO

-- 4. Transaction outcomes
WITH decided AS (
    SELECT transaction_id, MAX(CASE WHEN status = 'approved' THEN 1 ELSE 0 END) AS approved
    FROM #clean_payments
    WHERE quality_status = 'eligible' AND status IN ('approved', 'declined')
    GROUP BY transaction_id
)
SELECT COUNT(*) AS decided_transactions, SUM(approved) AS approved_transactions,
       ROUND(100.0 * SUM(approved) / NULLIF(COUNT(*), 0), 2) AS transaction_success_pct
FROM decided;
GO

-- 5. Customer and guest volume
SELECT COALESCE(customer_id, 'Guest') AS customer_segment,
       COUNT(*) AS approved_attempts, SUM(amount) AS approved_eur
FROM #clean_payments
WHERE quality_status = 'eligible' AND status = 'approved'
GROUP BY COALESCE(customer_id, 'Guest')
ORDER BY approved_eur DESC, customer_segment;
GO
