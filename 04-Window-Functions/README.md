# Day 4 · SQL Window Functions

The question I kept coming back to was whether I could add a useful comparison to a receipt without losing the receipt itself. This module works from that question up to a monthly retail review.

| Material | What to use it for |
| --- | --- |
| [Learning journal](Day-04.md) · [Examples](examples.sql) | Learn the window syntax and follow small reporting examples |
| [Practice questions](practice_questions.md) · [Worked SQL](solutions.sql) · [Solution notes](worked_solutions.md) | Work through 30 exercises across three difficulty levels |
| [Retail case study](business_case_study.md) · [Analysis SQL](case_study.sql) | Read the report and reproduce the business findings |
| [SQL Server Express results](verified_outputs.md) | Compare actual output excerpts and row counts |
| [Interview practice](interview_questions.md) | Rehearse 25 short answers aloud |
| [Independent assessment](final_assessment.md) | Complete and submit separately |

Run [setup.sql](setup.sql) and then the SQL files in the same SSMS query window. The fixture lives in temporary tables and disappears when the session closes. You can run setup again to reset the fixture. The data describes fictional single-product receipts priced in euro. It carries forward the original Day 2 customer and product names and adds customers, products, regional coverage and calendar history. The fixture uses the listed price for receipts whose discount is unreported. The optional discount field stays NULL for coverage checks.

To execute all worked queries, repeat setup and check the edge cases, run this from the module folder in PowerShell. The runner refreshes the Markdown output log.

```powershell
.\validate.ps1 -Server 'lpc:.\SQLEXPRESS'
```

[Return to the learning journal](../README.md) · [Progress tracker](../daily_progress.md)
