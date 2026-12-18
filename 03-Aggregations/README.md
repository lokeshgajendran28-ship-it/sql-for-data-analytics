# Day 3 · SQL Aggregations and Business Reporting

Build a retail scorecard in SQL Server Express. The lesson starts with simple counts and totals, then moves through grouping, conditional KPIs, monthly reporting and subtotals.

[18 December 2026 learning journal](learning_journal_2026-12-18.md) · [Open the SQLite practice lab](https://lokeshgajendran28-ship-it.github.io/sql-for-data-analytics/)

## Run the module

1. Open a SQL Server Express session in SSMS and run [setup.sql](setup.sql). Keep the same query window and connection for the remaining scripts. Setup resets only this module's local temporary tables.
2. Read [Day-03.md](Day-03.md) and run [examples.sql](examples.sql). Each topic links to its full SQL Server output.
3. Attempt the [30 practice questions](practice_questions.md). Review [solutions.sql](solutions.sql) and the [worked explanations](worked_solutions.md).
4. Read the [retail case study](business_case_study.md) and run [case_study.sql](case_study.sql).
5. Use the [25 interview questions and 30-minute speaking practice](interview_questions.md). Complete the [independent assessment](final_assessment.md) on your own.

## Validate

With Windows PowerShell, run this from the module folder. Use `-Server` for a different SQL Server Express instance.

```powershell
.\validate.ps1 -Server 'lpc:.\SQLEXPRESS'
```

The validator resets the dataset twice in one connection, runs each batch, checks hand-specified data and KPI assertions, and compares every result row with [expected_results.txt](expected_results.txt). It writes [verified_outputs.md](verified_outputs.md) after those checks pass. Use `-RefreshBaseline` only when intentionally changing the dataset or expected queries and reviewing the new results.

The independent assessment and speaking practice are pending learner completion.
