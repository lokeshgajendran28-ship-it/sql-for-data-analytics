export const day6Topics = [
  [
    "d6-example-1",
    "Day 6 · Profile the raw feed",
    "Count physical rows and compare with distinct attempt IDs to detect delivery replays.",
    "SELECT COUNT(*) AS raw_rows, COUNT(DISTINCT attempt_id) AS distinct_attempts\nFROM raw_payments"
  ],
  [
    "d6-example-2",
    "Day 6 · Find replay keys",
    "Group by the processor attempt key. A repeat can be a replay even when the amount is legitimate.",
    "SELECT attempt_id, COUNT(*) AS delivered_rows FROM raw_payments\nGROUP BY attempt_id HAVING COUNT(*) > 1 ORDER BY attempt_id"
  ],
  [
    "d6-example-3",
    "Day 6 · Make the replay decision visible",
    "ROW_NUMBER chooses the first delivery using the unique ingestion ID as a tie-breaker.",
    "SELECT ingest_id, attempt_id,\n       ROW_NUMBER() OVER (PARTITION BY attempt_id ORDER BY ingest_id) AS delivery_position\nFROM raw_payments ORDER BY attempt_id, ingest_id"
  ],
  [
    "d6-example-4",
    "Day 6 · Convert blanks to NULL",
    "TRIM removes padding. NULLIF then converts empty values into missing IDs.",
    "SELECT ingest_id, NULLIF(UPPER(TRIM(customer_raw)), '') AS customer_id\nFROM raw_payments ORDER BY ingest_id"
  ],
  [
    "d6-example-5",
    "Day 6 · Profile normalized categories",
    "Inspect categories after case and whitespace normalization to find aliases worth mapping.",
    "SELECT LOWER(TRIM(status_raw)) AS normalized_status, COUNT(*) AS deliveries\nFROM raw_payments GROUP BY LOWER(TRIM(status_raw)) ORDER BY normalized_status"
  ],
  [
    "d6-example-6",
    "Day 6 · Parse amount text safely",
    "SQLite uses a guarded training-feed parser. The SQL Server example uses TRY_CONVERT.",
    "SELECT ingest_id, CASE WHEN TRIM(amount_raw) GLOB '[0-9]*' AND TRIM(amount_raw) NOT GLOB '*[^0-9.]*' OR TRIM(amount_raw) = '-5.00' THEN CAST(TRIM(amount_raw) AS NUMERIC) END AS parsed_amount\nFROM raw_payments ORDER BY ingest_id"
  ],
  [
    "d6-example-7",
    "Day 6 · Preserve quality reasons",
    "Review rejected and out-of-scope attempts with their amount and currency for follow-up.",
    "SELECT attempt_id, amount, currency, quality_status FROM clean_payments\nWHERE quality_status <> 'eligible' ORDER BY attempt_id"
  ],
  [
    "d6-example-8",
    "Day 6 · Measure missing identity",
    "COUNT(customer_id) skips NULL. Subtracting from COUNT(*) measures anonymous attempts.",
    "SELECT COUNT(*) - COUNT(customer_id) AS missing_customer_ids FROM clean_payments"
  ],
  [
    "d6-example-9",
    "Day 6 · Keep unknown channels visible",
    "Group after standardizing labels so missing or unmapped channels stay visible in reporting.",
    "SELECT channel, COUNT(*) AS attempts FROM clean_payments GROUP BY channel ORDER BY channel"
  ],
  [
    "d6-example-10",
    "Day 6 · Preserve multiple attempts",
    "Group at transaction grain to find legitimate retries after ingestion replays are removed.",
    "SELECT transaction_id, COUNT(*) AS attempts FROM clean_payments\nGROUP BY transaction_id HAVING COUNT(*) > 1 ORDER BY transaction_id"
  ],
  [
    "d6-example-11",
    "Day 6 · Separate demand from decisions",
    "Pending activity belongs in operational volume but is outside the decided-attempt denominator.",
    "SELECT status, COUNT(*) AS attempts FROM clean_payments\nWHERE quality_status = 'eligible' GROUP BY status ORDER BY status"
  ],
  [
    "d6-example-12",
    "Day 6 · Define approved payment volume",
    "Add positive EUR amounts on eligible approved attempts. Approval alone does not establish settlement or revenue.",
    "SELECT SUM(amount) AS approved_eur FROM clean_payments\nWHERE quality_status = 'eligible' AND status = 'approved'"
  ],
  [
    "d6-example-13",
    "Day 6 · Count active identified customers",
    "DISTINCT removes repeated activity per customer. Anonymous payments are excluded from reach.",
    "SELECT COUNT(DISTINCT customer_id) AS identified_approved_customers FROM clean_payments\nWHERE quality_status = 'eligible' AND status = 'approved'"
  ],
  [
    "d6-example-14",
    "Day 6 · Audit daily eligible volume",
    "Aggregate by event day after cleaning so replays cannot inflate an ingestion spike.",
    "SELECT event_day, COUNT(*) AS eligible_attempts FROM clean_payments\nWHERE quality_status = 'eligible' GROUP BY event_day ORDER BY event_day"
  ],
  [
    "d6-example-15",
    "Day 6 · Check equal amounts independently",
    "Look for equal values across different attempt IDs. Amount is not a deduplication key.",
    "SELECT amount, COUNT(*) AS attempts FROM clean_payments\nWHERE quality_status = 'eligible' GROUP BY amount HAVING COUNT(*) > 1 ORDER BY amount"
  ]
];

export const day6Challenges = [
  [
    "d6-practice-1",
    "Beginner",
    "Day 6 · Exercise 01",
    "Return ingest ID and raw channel for missing or whitespace-only channels. Order by ingest ID.",
    "-- Use raw_payments or clean_payments to solve this exercise.",
    "SELECT ingest_id, channel_raw FROM raw_payments WHERE NULLIF(TRIM(channel_raw), '') IS NULL ORDER BY ingest_id"
  ],
  [
    "d6-practice-2",
    "Beginner",
    "Day 6 · Exercise 02",
    "Return ingest ID and original customer text for deliveries whose normalized ID is C01. Order by ingest ID.",
    "-- Use raw_payments or clean_payments to solve this exercise.",
    "SELECT ingest_id, customer_raw FROM raw_payments WHERE UPPER(TRIM(customer_raw)) = 'C01' ORDER BY ingest_id"
  ],
  [
    "d6-practice-3",
    "Beginner",
    "Day 6 · Exercise 03",
    "Return ingest ID and normalized status for each delivery. Sort by ingest ID.",
    "-- Use raw_payments or clean_payments to solve this exercise.",
    "SELECT ingest_id, LOWER(TRIM(status_raw)) AS normalized_status FROM raw_payments ORDER BY ingest_id"
  ],
  [
    "d6-practice-4",
    "Beginner",
    "Day 6 · Exercise 04",
    "List attempt ID and amount for nonpositive amounts. Order by attempt ID.",
    "-- Use raw_payments or clean_payments to solve this exercise.",
    "SELECT attempt_id, amount FROM clean_payments WHERE amount <= 0 ORDER BY attempt_id"
  ],
  [
    "d6-practice-5",
    "Beginner",
    "Day 6 · Exercise 05",
    "List attempt ID and currency for non-EUR attempts. Order by attempt ID.",
    "-- Use raw_payments or clean_payments to solve this exercise.",
    "SELECT attempt_id, currency FROM clean_payments WHERE currency <> 'EUR' ORDER BY attempt_id"
  ],
  [
    "d6-practice-6",
    "Beginner",
    "Day 6 · Exercise 06",
    "Return attempt ID and event day for eligible pending activity. Order by attempt ID.",
    "-- Use raw_payments or clean_payments to solve this exercise.",
    "SELECT attempt_id, event_day FROM clean_payments WHERE quality_status = 'eligible' AND status = 'pending' ORDER BY attempt_id"
  ],
  [
    "d6-practice-7",
    "Beginner",
    "Day 6 · Exercise 07",
    "List attempt ID and channel for guest attempts. Order by attempt ID.",
    "-- Use raw_payments or clean_payments to solve this exercise.",
    "SELECT attempt_id, channel FROM clean_payments WHERE customer_id IS NULL ORDER BY attempt_id"
  ],
  [
    "d6-practice-8",
    "Beginner",
    "Day 6 · Exercise 08",
    "Return sorted distinct normalized channels.",
    "-- Use raw_payments or clean_payments to solve this exercise.",
    "SELECT DISTINCT channel FROM clean_payments ORDER BY channel"
  ],
  [
    "d6-practice-9",
    "Beginner",
    "Day 6 · Exercise 09",
    "List attempt ID and amount for eligible amounts of at least €90. Sort by amount descending, then ID.",
    "-- Use raw_payments or clean_payments to solve this exercise.",
    "SELECT attempt_id, amount FROM clean_payments WHERE quality_status = 'eligible' AND amount >= 90 ORDER BY amount DESC, attempt_id"
  ],
  [
    "d6-practice-10",
    "Beginner",
    "Day 6 · Exercise 10",
    "Return one row with the smallest and largest eligible amount, in that order.",
    "-- Use raw_payments or clean_payments to solve this exercise.",
    "SELECT MIN(amount) AS minimum_amount, MAX(amount) AS maximum_amount FROM clean_payments WHERE quality_status = 'eligible'"
  ],
  [
    "d6-practice-11",
    "Intermediate",
    "Day 6 · Exercise 11",
    "Count attempts per quality status. Return status and count ordered by status.",
    "-- Use raw_payments or clean_payments to solve this exercise.",
    "SELECT quality_status, COUNT(*) AS attempts FROM clean_payments GROUP BY quality_status ORDER BY quality_status"
  ],
  [
    "d6-practice-12",
    "Intermediate",
    "Day 6 · Exercise 12",
    "Return each replay key, first ingestion ID and last ingestion ID. Order by key.",
    "-- Use raw_payments or clean_payments to solve this exercise.",
    "SELECT attempt_id, MIN(ingest_id) AS first_id, MAX(ingest_id) AS last_id FROM raw_payments GROUP BY attempt_id HAVING COUNT(*) > 1 ORDER BY attempt_id"
  ],
  [
    "d6-practice-13",
    "Intermediate",
    "Day 6 · Exercise 13",
    "Count eligible approved attempts per event day. Return day and count in day order.",
    "-- Use raw_payments or clean_payments to solve this exercise.",
    "SELECT event_day, COUNT(*) AS approvals FROM clean_payments WHERE quality_status = 'eligible' AND status = 'approved' GROUP BY event_day ORDER BY event_day"
  ],
  [
    "d6-practice-14",
    "Intermediate",
    "Day 6 · Exercise 14",
    "Return channel and approved EUR volume by channel. Sort by channel.",
    "-- Use raw_payments or clean_payments to solve this exercise.",
    "SELECT channel, SUM(amount) AS approved_eur FROM clean_payments WHERE quality_status = 'eligible' AND status = 'approved' GROUP BY channel ORDER BY channel"
  ],
  [
    "d6-practice-15",
    "Intermediate",
    "Day 6 · Exercise 15",
    "Return identified customer IDs and their distinct eligible transaction counts where the count is at least two. Sort by ID.",
    "-- Use raw_payments or clean_payments to solve this exercise.",
    "SELECT customer_id, COUNT(DISTINCT transaction_id) AS transactions FROM clean_payments WHERE quality_status = 'eligible' AND customer_id IS NOT NULL GROUP BY customer_id HAVING COUNT(DISTINCT transaction_id) >= 2 ORDER BY customer_id"
  ],
  [
    "d6-practice-16",
    "Intermediate",
    "Day 6 · Exercise 16",
    "Return status and total requested eligible EUR for each status. Sort by status.",
    "-- Use raw_payments or clean_payments to solve this exercise.",
    "SELECT status, SUM(amount) AS requested_eur FROM clean_payments WHERE quality_status = 'eligible' GROUP BY status ORDER BY status"
  ],
  [
    "d6-practice-17",
    "Intermediate",
    "Day 6 · Exercise 17",
    "Return channel and average approved eligible EUR amount rounded to two decimals. Sort by channel.",
    "-- Use raw_payments or clean_payments to solve this exercise.",
    "SELECT channel, ROUND(AVG(amount), 2) AS avg_approved_eur FROM clean_payments WHERE quality_status = 'eligible' AND status = 'approved' GROUP BY channel ORDER BY channel"
  ],
  [
    "d6-practice-18",
    "Intermediate",
    "Day 6 · Exercise 18",
    "Return each event day containing exclusions and its excluded attempt count. Sort by day.",
    "-- Use raw_payments or clean_payments to solve this exercise.",
    "SELECT event_day, COUNT(*) AS exclusions FROM clean_payments WHERE quality_status <> 'eligible' GROUP BY event_day ORDER BY event_day"
  ],
  [
    "d6-practice-19",
    "Intermediate",
    "Day 6 · Exercise 19",
    "Find EUR attempts that were approved but have an unusable amount. Return attempt ID and quality status in ID order.",
    "-- Use raw_payments or clean_payments to solve this exercise.",
    "SELECT attempt_id, quality_status FROM clean_payments WHERE currency = 'EUR' AND status = 'approved' AND quality_status IN ('missing_amount', 'invalid_amount', 'nonpositive_amount') ORDER BY attempt_id"
  ],
  [
    "d6-practice-20",
    "Intermediate",
    "Day 6 · Exercise 20",
    "Return channel, eligible decline count and eligible declined requested EUR. Sort by channel.",
    "-- Use raw_payments or clean_payments to solve this exercise.",
    "SELECT channel, COUNT(*) AS declines, SUM(amount) AS declined_eur FROM clean_payments WHERE quality_status = 'eligible' AND status = 'declined' GROUP BY channel ORDER BY channel"
  ],
  [
    "d6-practice-21",
    "Advanced",
    "Day 6 · Exercise 21",
    "Return transaction ID and decided attempt count for eligible transactions with both an approval and a decline. Sort by ID.",
    "-- Use raw_payments or clean_payments to solve this exercise.",
    "SELECT transaction_id, COUNT(*) AS decided_attempts FROM clean_payments WHERE quality_status = 'eligible' AND status IN ('approved', 'declined') GROUP BY transaction_id HAVING COUNT(DISTINCT status) = 2 ORDER BY transaction_id"
  ],
  [
    "d6-practice-22",
    "Advanced",
    "Day 6 · Exercise 22",
    "Return identified customers with at least two distinct approved eligible transactions. Return ID and count, ordered by ID.",
    "-- Use raw_payments or clean_payments to solve this exercise.",
    "SELECT customer_id, COUNT(DISTINCT transaction_id) AS approved_transactions FROM clean_payments WHERE quality_status = 'eligible' AND status = 'approved' AND customer_id IS NOT NULL GROUP BY customer_id HAVING COUNT(DISTINCT transaction_id) >= 2 ORDER BY customer_id"
  ],
  [
    "d6-practice-23",
    "Advanced",
    "Day 6 · Exercise 23",
    "Return the percentage of raw deliveries removed as replays, rounded to two decimals.",
    "-- Use raw_payments or clean_payments to solve this exercise.",
    "SELECT ROUND(100.0 * (COUNT(*) - COUNT(DISTINCT attempt_id)) / NULLIF(COUNT(*), 0), 2) AS replay_pct FROM raw_payments"
  ],
  [
    "d6-practice-24",
    "Advanced",
    "Day 6 · Exercise 24",
    "Return day, approved eligible EUR volume, and running approved volume for days containing eligible approvals. Sort by day.",
    "-- Use raw_payments or clean_payments to solve this exercise.",
    "WITH daily AS (SELECT event_day, SUM(amount) AS approved_eur FROM clean_payments WHERE quality_status = 'eligible' AND status = 'approved' GROUP BY event_day)\nSELECT event_day, approved_eur, SUM(approved_eur) OVER (ORDER BY event_day ROWS UNBOUNDED PRECEDING) AS running_eur FROM daily ORDER BY event_day"
  ],
  [
    "d6-practice-25",
    "Advanced",
    "Day 6 · Exercise 25",
    "Rank known customers by eligible approved volume with DENSE_RANK. Return ID, volume and rank in rank then ID order.",
    "-- Use raw_payments or clean_payments to solve this exercise.",
    "WITH totals AS (SELECT customer_id, SUM(amount) AS approved_eur FROM clean_payments WHERE quality_status = 'eligible' AND status = 'approved' AND customer_id IS NOT NULL GROUP BY customer_id)\nSELECT customer_id, approved_eur, DENSE_RANK() OVER (ORDER BY approved_eur DESC) AS volume_rank FROM totals ORDER BY volume_rank, customer_id"
  ],
  [
    "d6-practice-26",
    "Advanced",
    "Day 6 · Exercise 26",
    "Return each channel with eligible attempts and its approval percentage among decided attempts. Preserve NULL if a channel has no decisions. Sort by channel.",
    "-- Use raw_payments or clean_payments to solve this exercise.",
    "SELECT channel, ROUND(100.0 * SUM(CASE WHEN status = 'approved' THEN 1 ELSE 0 END) / NULLIF(SUM(CASE WHEN status IN ('approved', 'declined') THEN 1 ELSE 0 END), 0), 2) AS approval_pct FROM clean_payments WHERE quality_status = 'eligible' GROUP BY channel ORDER BY channel"
  ],
  [
    "d6-practice-27",
    "Advanced",
    "Day 6 · Exercise 27",
    "Find transactions with eligible declines and no eligible approvals. Return sorted transaction IDs.",
    "-- Use raw_payments or clean_payments to solve this exercise.",
    "SELECT transaction_id FROM clean_payments WHERE quality_status = 'eligible' GROUP BY transaction_id HAVING SUM(CASE WHEN status = 'declined' THEN 1 ELSE 0 END) > 0 AND SUM(CASE WHEN status = 'approved' THEN 1 ELSE 0 END) = 0 ORDER BY transaction_id"
  ],
  [
    "d6-practice-28",
    "Advanced",
    "Day 6 · Exercise 28",
    "Return known-identity EUR volume, guest EUR volume and guest share rounded to two decimals, using eligible approvals.",
    "-- Use raw_payments or clean_payments to solve this exercise.",
    "WITH amounts AS (SELECT SUM(CASE WHEN customer_id IS NOT NULL THEN amount ELSE 0 END) AS known_eur, SUM(CASE WHEN customer_id IS NULL THEN amount ELSE 0 END) AS guest_eur FROM clean_payments WHERE quality_status = 'eligible' AND status = 'approved')\nSELECT known_eur, guest_eur, ROUND(100.0 * guest_eur / NULLIF(known_eur + guest_eur, 0), 2) AS guest_pct FROM amounts"
  ],
  [
    "d6-practice-29",
    "Advanced",
    "Day 6 · Exercise 29",
    "Return the count of eligible approved attempts beyond the first per transaction, a flag for possible double counting.",
    "-- Use raw_payments or clean_payments to solve this exercise.",
    "WITH approved AS (SELECT transaction_id, COUNT(*) AS approvals FROM clean_payments WHERE quality_status = 'eligible' AND status = 'approved' GROUP BY transaction_id)\nSELECT COALESCE(SUM(approvals - 1), 0) AS additional_approvals FROM approved"
  ],
  [
    "d6-practice-30",
    "Advanced",
    "Day 6 · Exercise 30",
    "Reconcile canonical eligible attempts into approved, declined, pending and unknown counts. Return those four counts followed by the residual.",
    "-- Use raw_payments or clean_payments to solve this exercise.",
    "WITH totals AS (SELECT COUNT(*) AS eligible, SUM(CASE WHEN status = 'approved' THEN 1 ELSE 0 END) AS approvals, SUM(CASE WHEN status = 'declined' THEN 1 ELSE 0 END) AS declines, SUM(CASE WHEN status = 'pending' THEN 1 ELSE 0 END) AS pending, SUM(CASE WHEN status = 'unknown' THEN 1 ELSE 0 END) AS unknown_status FROM clean_payments WHERE quality_status = 'eligible')\nSELECT approvals, declines, pending, unknown_status, eligible - approvals - declines - pending - unknown_status AS residual FROM totals"
  ]
];

export const day6Flashcards = [
  [
    "What is data profiling?",
    "It is checking counts, blanks, categories and ranges before deciding what to clean."
  ],
  [
    "What is the grain of a table?",
    "It is what one row represents, such as a delivery, an attempt or a transaction."
  ],
  [
    "What does NULL mean?",
    "It means a value is missing or unknown. Use IS NULL to find it."
  ],
  [
    "How does COUNT(column) handle NULL?",
    "It skips NULL values. COUNT(*) counts rows."
  ],
  [
    "How do you turn whitespace into NULL?",
    "Trim the value first, then use NULLIF with an empty string."
  ],
  [
    "What does TRIM remove?",
    "It removes leading and trailing spaces by default. Check whether source tabs or other whitespace also need explicit handling."
  ],
  [
    "When would you use COALESCE?",
    "Use it to choose the first available value, for example to show a Guest label in a report."
  ],
  [
    "What is TRY_CONVERT?",
    "It converts compatible values and usually returns NULL when the text cannot be parsed."
  ],
  [
    "Why use decimal for EUR amounts?",
    "Decimal stores a fixed number of digits exactly, which helps preserve cent-level amounts."
  ],
  [
    "How do you detect duplicated keys?",
    "Group by the key and look for groups with more than one row."
  ],
  [
    "Why is DISTINCT sometimes insufficient for deduplication?",
    "A replay can differ in ingestion metadata. Use the business key and a clear rule for retaining a row."
  ],
  [
    "What makes ROW_NUMBER deterministic?",
    "The ordering must uniquely identify which row comes first within each group."
  ],
  [
    "What is the difference between a replay and a retry?",
    "A replay delivers the same attempt again. A retry is a new attempt on the same transaction."
  ],
  [
    "How do you handle unfamiliar status values?",
    "Keep an unknown category and ask the source owner to confirm its meaning before mapping it."
  ],
  [
    "How do you calculate approval rate?",
    "Divide eligible approved attempts by eligible decided attempts, using the same scope in both counts."
  ],
  [
    "Why use NULLIF in a denominator?",
    "It gives an undefined rate as NULL when the denominator is zero."
  ],
  [
    "Why keep currencies separate?",
    "Amounts in different currencies represent different units. Combine them only with an agreed FX process."
  ],
  [
    "How do you reconcile a cleaning pipeline?",
    "Show that incoming rows equal retained rows plus removed deliveries, and account for excluded rows with reasons."
  ],
  [
    "Is approved amount the same as settled amount?",
    "Settlement is a later step. The two totals can differ because of capture, reversals or timing."
  ],
  [
    "How would you explain a low approval rate to a stakeholder?",
    "Give the denominator and time window first. Then compare segments and check reason codes before proposing a cause."
  ]
];

export const day6Quiz = [
  [
    "Which ID should be used to remove delivery replays?",
    [
      "Transaction ID",
      "Attempt ID",
      "Customer ID"
    ],
    1,
    "A transaction may have legitimate retries with different attempt IDs."
  ],
  [
    "Which statuses count toward decided-attempt approval rate?",
    [
      "Approved and declined",
      "All statuses",
      "Approved and pending"
    ],
    0,
    "Pending attempts have no decision yet."
  ],
  [
    "How should eligible guest payments affect approved EUR volume?",
    [
      "Exclude them",
      "Give each a new customer ID",
      "Include them without counting them as identified customers"
    ],
    2,
    "Guest identity is unknown, but their eligible approved amounts still count."
  ],
  [
    "How should the EUR scorecard handle valid GBP amounts?",
    [
      "Sum them as EUR",
      "Exclude and track them separately",
      "Treat them as zero"
    ],
    1,
    "Keep each currency separate until a documented FX conversion applies."
  ],
  [
    "What should an approval rate show for zero decisions?",
    [
      "NULL",
      "100%",
      "0%"
    ],
    0,
    "With no decided attempts, the rate is undefined."
  ]
];
