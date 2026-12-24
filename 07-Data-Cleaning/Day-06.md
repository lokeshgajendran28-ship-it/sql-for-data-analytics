# Day 6 · Data Cleaning for Payment Analytics

Clean a synthetic card payment feed before reporting customer activity or payment performance. The scenario is designed for Data Analyst, BI Analyst and Customer Insights Analyst practice in Ireland, including merchant-acquiring work. It uses no Global Payments data, policies or performance benchmarks.

## 1. Identify what a row represents

A data analyst should be able to describe one row before adding amounts. Here, `#raw_payments` has one row per delivery, and `ingest_id` identifies that delivery. The processor's `attempt_id` identifies an authorization attempt. A single `transaction_id` can have more than one attempt if the customer retries. For example, A02 and A03 are two decisions for T02. Two deliveries of A01 represent one attempt. Reconcile these levels before joining this feed to another table.

Use `COUNT(*)` to count deliveries and `COUNT(DISTINCT attempt_id)` to count distinct attempts. Group and use `HAVING COUNT(*) > 1` to inspect repeated keys. The sample treats duplicates as exact source replays and keeps the first delivery using `ROW_NUMBER() OVER (PARTITION BY attempt_id ORDER BY ingest_id)`. Confirm with the source owner whether later deliveries contain corrections before using a first-wins rule in a real feed.

## 2. Standardize text and categories

`TRIM` removes outer spaces. Apply `UPPER` to case-insensitive customer IDs and currencies and `LOWER` to source categories. `NULLIF(TRIM(customer_raw), '')` turns a blank string into SQL NULL. A guest payment can still contribute to approved volume, but a missing ID cannot establish who paid or whether they returned. Apply display labels such as Guest at presentation time.

The source contract for this exercise maps both `approved` and `ok` to approved. Use an explicit `CASE` mapping so pending and unknown statuses stay distinguishable. Use `unknown` when the channel is absent or unfamiliar and preserve the original source for investigation. In a BI model, document mappings and track changes with the source owner.

## 3. Parse amounts and document exclusions

In T-SQL, `TRY_CONVERT(decimal(12,2), NULLIF(TRIM(amount_raw), ''))` handles expected numeric text while leaving unparseable values as NULL. Keep missing and malformed inputs distinct by inspecting the cleaned text before the parsed amount. Reject zero and negative authorizations under this sample contract. A feed that carries reversals or refunds would need an event-type rule and a separate treatment for signed amounts.

The scorecard reports positive EUR amounts. Keep valid GBP values outside the EUR population and retain explicit quality reasons. Check whether a field can carry multiple issues. Our `CASE` assigns one primary reason in a documented order, so counts can reconcile. The browser lab uses SQLite with a guarded parser for these fixtures. SQL Server Express supplies the authoritative T-SQL outputs.

## 4. Choose the decision denominator

Attempt approval rate = approved eligible attempts ÷ approved and declined eligible attempts. Pending and unknown decisions are outside the rate. Use `NULLIF(denominator, 0)` to return an undefined rate when there are zero decisions. Multiplying by `100.0` keeps integer division from truncating the result.

Transaction success rate = eligible transactions with at least one approval ÷ eligible transactions with at least one decided attempt. Aggregate to one row per transaction first. A failed attempt followed by approval lowers the attempt rate but keeps the parent transaction successful. Approved volume measures authorizations at attempt grain. A production financial report also needs capture, reversal, settlement and multi-approval checks.

## 5. Reconcile before publishing

Confirm raw deliveries = canonical attempts + removed replays. Confirm canonical attempts = eligible attempts + exclusions. Check that eligible status buckets add up to the eligible count, and compare the approved total across channel and customer breakdowns. Review counts beside rates to prevent a one-attempt segment from looking like a reliable benchmark.

The [annotated SQL examples](examples.sql) walk through replay detection, parsing, exclusions, customer identity, approved volume and daily trends. Use the [case study](business_case_study.md) to practise explaining the results to a merchant operations stakeholder.
