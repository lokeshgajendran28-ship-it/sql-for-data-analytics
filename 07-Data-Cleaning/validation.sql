-- Run after setup.sql in the same session.
IF (SELECT COUNT(*) FROM #raw_payments) <> 18
   OR (SELECT COUNT(*) FROM #clean_payments) <> 17
   OR EXISTS (SELECT attempt_id FROM #clean_payments GROUP BY attempt_id HAVING COUNT(*) > 1)
    THROW 51000, 'Replay reconciliation failed.', 1;

IF (SELECT COUNT(*) FROM #clean_payments WHERE quality_status = 'eligible') <> 13
   OR (SELECT COUNT(DISTINCT quality_status) FROM #clean_payments WHERE quality_status <> 'eligible') <> 4
   OR NOT EXISTS (SELECT 1 FROM #clean_payments WHERE attempt_id = 'A15' AND quality_status = 'missing_amount')
    THROW 51001, 'Quality classification failed.', 1;

IF (SELECT COUNT(*) FROM #clean_payments WHERE quality_status = 'eligible' AND status = 'approved') <> 8
   OR (SELECT COUNT(*) FROM #clean_payments WHERE quality_status = 'eligible' AND status = 'declined') <> 4
   OR (SELECT SUM(amount) FROM #clean_payments WHERE quality_status = 'eligible' AND status = 'approved') <> 560.00
   OR (SELECT COUNT(DISTINCT transaction_id) FROM #clean_payments WHERE quality_status = 'eligible' AND status IN ('approved', 'declined')) <> 11
    THROW 51002, 'Payment KPI reconciliation failed.', 1;

IF NOT EXISTS (SELECT 1 FROM #clean_payments WHERE attempt_id = 'A06' AND customer_id IS NULL AND quality_status = 'eligible')
   OR NOT EXISTS (SELECT 1 FROM #clean_payments WHERE attempt_id = 'A13' AND channel = 'unknown')
   OR NOT EXISTS (SELECT 1 FROM #clean_payments WHERE attempt_id = 'A16' AND status = 'approved')
    THROW 51003, 'Normalization failed.', 1;

PRINT 'All Day 6 replay, scope, KPI and normalization assertions passed.';
GO
