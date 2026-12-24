# Day 6 SQL interview questions

### 1. What is data profiling?

It is checking counts, blanks, categories and ranges before deciding what to clean.

### 2. What is the grain of a table?

It is what one row represents, such as a delivery, an attempt or a transaction.

### 3. What does NULL mean?

It means a value is missing or unknown. Use IS NULL to find it.

### 4. How does COUNT(column) handle NULL?

It skips NULL values. COUNT(*) counts rows.

### 5. How do you turn whitespace into NULL?

Trim the value first, then use NULLIF with an empty string.

### 6. What does TRIM remove?

It removes leading and trailing spaces by default. Check whether source tabs or other whitespace also need explicit handling.

### 7. When would you use COALESCE?

Use it to choose the first available value, for example to show a Guest label in a report.

### 8. What is TRY_CONVERT?

It converts compatible values and usually returns NULL when the text cannot be parsed.

### 9. Why use decimal for EUR amounts?

Decimal stores a fixed number of digits exactly, which helps preserve cent-level amounts.

### 10. How do you detect duplicated keys?

Group by the key and look for groups with more than one row.

### 11. Why is DISTINCT sometimes insufficient for deduplication?

A replay can differ in ingestion metadata. Use the business key and a clear rule for retaining a row.

### 12. What makes ROW_NUMBER deterministic?

The ordering must uniquely identify which row comes first within each group.

### 13. What is the difference between a replay and a retry?

A replay delivers the same attempt again. A retry is a new attempt on the same transaction.

### 14. How do you handle unfamiliar status values?

Keep an unknown category and ask the source owner to confirm its meaning before mapping it.

### 15. How do you calculate approval rate?

Divide eligible approved attempts by eligible decided attempts, using the same scope in both counts.

### 16. Why use NULLIF in a denominator?

It gives an undefined rate as NULL when the denominator is zero.

### 17. Why keep currencies separate?

Amounts in different currencies represent different units. Combine them only with an agreed FX process.

### 18. How do you reconcile a cleaning pipeline?

Show that incoming rows equal retained rows plus removed deliveries, and account for excluded rows with reasons.

### 19. Is approved amount the same as settled amount?

Settlement is a later step. The two totals can differ because of capture, reversals or timing.

### 20. How would you explain a low approval rate to a stakeholder?

Give the denominator and time window first. Then compare segments and check reason codes before proposing a cause.
