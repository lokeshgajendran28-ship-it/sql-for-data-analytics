# SQL for Data Analytics

I’m Lokesh Gajendran, a Dublin-based data analyst. This repository follows my SQL learning path from query fundamentals to business reporting. I use fictional retail data to practise writing SQL, checking results and explaining them in business terms.

![SQL Server Express](https://img.shields.io/badge/SQL_Server-Express-9B272D)
![SQLite](https://img.shields.io/badge/SQLite-Browser_Lab-166876?logo=sqlite)
![JavaScript](https://img.shields.io/badge/JavaScript-Interactive_Lab-26334A?logo=javascript)
![GitHub Pages](https://img.shields.io/badge/GitHub_Pages-Learning_Lab-26334A?logo=github)

[Open the interactive SQL lab](https://lokeshgajendran28-ship-it.github.io/sql-for-data-analytics/) · [Latest learning journal](03-Aggregations/learning_journal_2026-12-18.md) · [Progress tracker](daily_progress.md)

## Learning dashboard

| Track | Progress | Basis |
| --- | --- | --- |
| Guided modules | `■■■■□□□□□` **44% · 4 of 9** | Four completed modules across the nine learning-path sections below. |
| Independent assessments | `□□□□` **0% · 0 of 4 recorded** | Four assessments are available and awaiting learner completion or review. |

| Module | Guided status | Where to start |
| --- | --- | --- |
| [Day 1 · SQL Fundamentals](01-SQL-Fundamentals/) | Complete | [Lesson](01-SQL-Fundamentals/Day-01.md) · [Verified SQL output](01-SQL-Fundamentals/verified_outputs.md) |
| [Day 2 · SQL Joins](02-SQL-Joins/) | Complete | [Lesson](02-SQL-Joins/Day-02.md) · [Verified SQL output](02-SQL-Joins/verified_outputs.md) |
| [Day 3 · Aggregations and Business Reporting](03-Aggregations/) | Complete | [Lesson](03-Aggregations/Day-03.md) · [Verified SQL output](03-Aggregations/verified_outputs.md) |
| [Day 4 · SQL Window Functions](04-Window-Functions/) | Complete | [Lesson](04-Window-Functions/Day-04.md) · [Verified SQL output](04-Window-Functions/verified_outputs.md) |
| [Subqueries](04-Subqueries/) | Planned | [Section outline](04-Subqueries/README.md) |
| [Common Table Expressions](05-CTEs/) | Planned | [Section outline](05-CTEs/README.md) |
| [Data Cleaning](07-Data-Cleaning/) | Planned | [Section outline](07-Data-Cleaning/README.md) |
| [Business Case Studies](08-Business-Case-Studies/) | Planned | [Section outline](08-Business-Case-Studies/README.md) |
| [Interview Questions](09-Interview-Questions/) | Planned | [Section outline](09-Interview-Questions/README.md) |

The planned case study and interview sections are dedicated future modules. The completed modules already include their own case studies and interview practice.

<details>
<summary>SQL exercises and worked solutions</summary>

| Module | Exercises | Solutions |
| --- | --- | --- |
| Day 1 | [Practice questions](01-SQL-Fundamentals/practice_questions.md) | [SQL solutions](01-SQL-Fundamentals/solutions.sql) |
| Day 2 | [Practice questions](02-SQL-Joins/practice_questions.md) | [SQL solutions](02-SQL-Joins/solutions.sql) · [Explanations](02-SQL-Joins/worked_solutions.md) |
| Day 3 | [30 practice questions](03-Aggregations/practice_questions.md) | [SQL solutions](03-Aggregations/solutions.sql) · [Explanations](03-Aggregations/worked_solutions.md) |
| Day 4 | [Practice questions](04-Window-Functions/practice_questions.md) | [SQL solutions](04-Window-Functions/solutions.sql) · [Explanations](04-Window-Functions/worked_solutions.md) |

</details>

<details>
<summary>Interview questions and speaking practice</summary>

- [Day 1 interview questions](01-SQL-Fundamentals/interview_questions.md) · [Speaking practice](01-SQL-Fundamentals/speaking_practice.md)
- [Day 2 interview questions](02-SQL-Joins/interview_questions.md)
- [Day 3 interview questions](03-Aggregations/interview_questions.md) · [30-minute speaking practice](03-Aggregations/interview_questions.md#30-minute-english-communication-practice)
- [Day 4 interview questions](04-Window-Functions/interview_questions.md)
- [Browser flashcards and knowledge check](https://lokeshgajendran28-ship-it.github.io/sql-for-data-analytics/#interview)

</details>

## Business case study findings

| Case study | What the queries showed |
| --- | --- |
| [Day 1 · Retail sales](01-SQL-Fundamentals/business_case_study.md) | 12 sale lines and 26 units generated €1,997.10 in gross sales. Furniture led revenue, while Accessories led units. |
| [Day 2 · Order joins](02-SQL-Joins/business_case_study.md) | Four completed November orders produced €252.00 in sales. A pending order lacked line details. |
| [Day 3 · Harbour Home & Trail](03-Aggregations/business_case_study.md) | Seven of 12 orders completed, generating €655.00 at €93.57 AOV. April led with €290.00. Line and order totals reconciled after replay removal. |
| [Day 4 · Retail receipts](04-Window-Functions/business_case_study.md) | The clean feed contained 630 receipts and €40,592 in revenue. November revenue rose 105.80% from October. |

## Latest entry · 18 December 2026

Day 3’s guided SQL passed all 55 batches on SQL Server Express. The dated journal includes the monthly scorecard SQL, category revenue SQL and their actual result tables. The independent assessment remains pending learner completion. [Day 3 learning journal](03-Aggregations/learning_journal_2026-12-18.md) · [All verified results](03-Aggregations/verified_outputs.md) · [Day 3 discussion](https://github.com/lokeshgajendran28-ship-it/sql-for-data-analytics/discussions/1) · [Day 3 release](https://github.com/lokeshgajendran28-ship-it/sql-for-data-analytics/releases/tag/day-03-aggregations)

## Run the SQL

- **In the browser.** The [learning lab](https://lokeshgajendran28-ship-it.github.io/sql-for-data-analytics/) runs SQLite through sql.js and WebAssembly using a copy of the Day 3 retail dataset. It stores challenge progress, quiz answers and theme preferences in your browser.
- **In SQL Server Express.** Follow the setup instructions in the module you’re studying. In [Day 3](03-Aggregations/), run `setup.sql` and the worked scripts in the same SQL Server session, or use `validate.ps1` to compare results with the saved baseline.
- **Dialect differences.** The lab uses SQLite’s `LIMIT` and `date(..., 'start of month')`. Run the repository’s T-SQL examples using `TOP`, `DATEFROMPARTS`, `ROLLUP` and `GROUPING SETS` in SQL Server.

To serve the lab locally, run `python -m http.server 8000 --directory docs` with Python installed and open `http://localhost:8000`. The pinned [sql.js 1.13.0](https://github.com/sql-js/sql.js/releases/tag/v1.13.0) runtime is included with its [MIT license](docs/vendor/sql.js/LICENSE).

**Lokesh Gajendran** · [LinkedIn](https://www.linkedin.com/in/lokesh-gajendran/) · [Portfolio](https://lokeshgajendran28-ship-it.github.io/)
