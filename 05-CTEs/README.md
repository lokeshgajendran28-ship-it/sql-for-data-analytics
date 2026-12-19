# Day 5 · Subqueries and Common Table Expressions

19 December 2026 · [Open the interactive SQL Learning Lab](https://lokeshgajendran28-ship-it.github.io/sql-for-data-analytics/)

- [Lesson and 15 worked examples](Day-05.md) · [Runnable T-SQL](examples.sql)
- [30 practical exercises](practice_questions.md) · [Separate SQL solutions](solutions.sql)
- [20 interview questions and simple answers](interview_questions.md)
- [Retail case study](business_case_study.md) · [Six reporting queries](case_study.sql)
- [SQL Server Express outputs](verified_outputs.md) · [Learning journal](learning_journal_2026-12-19.md)
- [Independent assessment](final_assessment.md) · Pending learner completion

## Run in SQL Server Express

In one SQL Server session, run [Day 3 setup](../03-Aggregations/setup.sql), then [Day 5 setup](setup.sql), then any Day 5 script. The session-local tables mirror the Learning Lab's retail data, with a roster and employee hierarchy added. Orders carry transaction regions and customers carry home regions. Line revenue is net of discounts and uses one row per source line ID.

From PowerShell, run `./05-CTEs/validate.ps1` from the repository root to regenerate the verified tables. Pass `-Server` to use a different local Express instance. In the browser, choose a Day 5 example from the topic menu. The browser uses SQLite names without the SQL Server temporary table prefixes.
