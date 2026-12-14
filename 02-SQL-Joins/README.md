# Day 2 · SQL Joins

**14 December 2026** · SQL Server Express · Fictional retail data

I use six related tables to follow a sale from customer to order line, check staffing assignments and find records that a report might otherwise drop.

1. Run [setup.sql](setup.sql) in SSMS or with `sqlcmd`. It creates `RetailJoinsTraining` if needed and refreshes the six Day 2 practice tables on every run. Keep personal queries and data outside those tables. The server login needs permission to create the training database on the first run.
2. Read the [lesson](Day-02.md) and run the [12 examples](examples.sql).
3. Try the [20 guided exercises](practice_questions.md), then review the [worked explanations](worked_solutions.md) and [solution SQL](solutions.sql).
4. Work through the [retail sales case study](business_case_study.md) and its [four queries](case_study.sql).
5. Use the [20 interview questions](interview_questions.md) for spoken practice.
6. Complete the [independent assessment](final_assessment.md) separately.

## Check the results

The [expected rows](expected_results.txt) are listed in query order under each query ID. Pipes separate columns and semicolons separate rows. The [execution log](verified_outputs.md) shows the actual result sets returned by SQL Server Express.

Run the validator in PowerShell with a Windows account that can access your local Express instance. It runs setup twice, compares all 36 result sets on each pass and writes the execution log after both passes succeed.

```powershell
.\validate.ps1 -Server '.\SQLEXPRESS'
```

[Learning progress](../daily_progress.md)
