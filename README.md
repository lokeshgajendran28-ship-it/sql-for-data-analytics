# SQL for Data Analytics

I’m Lokesh Gajendran, a Dublin-based data analyst. I use this repository to practise SQL Server, document the queries I work through, and explain what the results mean for a business. The retail data is fictional and priced in euro.

## Learning journal

**Day 1 — SQL Fundamentals | Completed**

Today I worked through SQL fundamentals using a retail sales dataset. In guided practice, I wrote queries to select columns, list unique categories and filter sales by city and quantity. The remaining worked examples and solutions cover sorting, date ranges, text matching, aggregation and missing values. The walkthrough helped me connect each clause to a reporting question.

### Progress

| Area | Status | Evidence |
| --- | --- | --- |
| Day 1 guided materials | **100% complete** | [Lesson and setup](01-SQL-Fundamentals/) |
| Practical exercises | 15 worked solutions with AI assistance, plus seven learner-submitted queries verified in guided practice | [Exercises](01-SQL-Fundamentals/practice_questions.md) · [Solutions](01-SQL-Fundamentals/solutions.sql) |
| SQL Server Express | 32 supplied queries tested | [Actual query outputs](01-SQL-Fundamentals/verified_outputs.md) |
| Retail analysis | Complete | [Business case study](01-SQL-Fundamentals/business_case_study.md) |
| Interview preparation | 15 questions with spoken answers and follow-ups | [Interview questions](01-SQL-Fundamentals/interview_questions.md) · [Speaking practice](01-SQL-Fundamentals/speaking_practice.md) |
| Independent assessment | Awaiting submission and review | [10-question assessment](01-SQL-Fundamentals/final_assessment.md) · [Progress log](01-SQL-Fundamentals/daily_progress.md) |

### What the retail queries showed

The main sample contained **12 sale lines, 26 units and €1,997.10 in gross sales**. Cork led by location at **€915.00**. Furniture led by revenue at **€790.30**, while Accessories sold the most units (**12**). The split matters because the category selling the most units can bring in less revenue. I’d check margins and compare several full periods before making a stock recommendation.

### What I’m taking into Day 2

- I’ll decide what each row in the result represents before choosing a count, total or average.
- I’ll use `WHERE` to decide which rows go into a total and `HAVING` to decide which groups appear in the report.
- I’ll check whether a table contains order IDs before calculating average order value. In Day 1 that metric uses a separate practice table with order IDs.

Next I’ll practise `INNER JOIN` and `LEFT JOIN`, check whether a join key is unique, and compare row counts before and after a join. My goal is to explain why an unmatched product may disappear from one report and stay visible in another.

## Day 2 · SQL Joins

**Day 2 — SQL Joins | Completed (guided materials and validated exercises)**

I use a six-table retail database to practise joins, trace order lines and keep unmatched records visible when the report calls for them. The 20 AI-assisted worked exercises, 12 lesson examples and four case study queries were checked against expected results on SQL Server Express after two setup runs.

The November case study shows four completed orders, 11 units and €252.00 in sales. It also flags a pending order with no line details for an operations review.

[Day 2 lesson and setup](02-SQL-Joins/) · [SQL Server Express results](02-SQL-Joins/verified_outputs.md) · [Retail case study](02-SQL-Joins/business_case_study.md)

## Day 3 · SQL Aggregations and Business Reporting

**Completed (guided materials and validated exercises)**

On 18 December 2026, the guided exercises were revalidated on SQL Server Express. The retail scorecard combines grouped counts, conditional KPIs, calendar-based revenue and subtotals. SQL Server Express ran 16 lesson examples, 30 worked solutions, seven case study reports and two assertion batches. The independent assessment and speaking practice are pending learner completion.

The January–May sample contains 12 orders and seven completions. Completed revenue reconciles to €655.00, with an overall AOV of €93.57. April leads at €290.00.

[Day 3 lesson and setup](03-Aggregations/) · [SQL Server Express results](03-Aggregations/verified_outputs.md) · [Retail case study](03-Aggregations/business_case_study.md) · [18 December 2026 learning journal](03-Aggregations/learning_journal_2026-12-18.md) · [Progress tracker](daily_progress.md)

## Day 4 · SQL Window Functions

**Completed (guided materials and validated exercises)**

I use a year of retail receipts to compare regional performance, investigate duplicate imports and track month-over-month revenue. SQL Server Express executed 10 lesson examples, 30 worked exercises and four case study queries. The edge-case assertions passed after setup ran twice. The independent assessment is awaiting submission and review.

The clean feed contains 630 receipts and €40,592 in revenue. November revenue rose 105.80% from October, with Home Office accounting for 68.60% of the increase.

[Day 4 lesson and setup](04-Window-Functions/) · [SQL Server Express results](04-Window-Functions/verified_outputs.md) · [Retail case study](04-Window-Functions/business_case_study.md)


## Run the Day 1 materials

1. Connect to SQL Server 2016 or later using SSMS or `sqlcmd`.
2. Run [setup.sql](01-SQL-Fundamentals/setup.sql). It creates `RetailSalesTraining` if needed and leaves existing training tables intact.
3. Read the [fundamentals lesson](01-SQL-Fundamentals/Day-01.md), run the [examples](01-SQL-Fundamentals/examples.sql), then compare the results with the [output log](01-SQL-Fundamentals/verified_outputs.md).

With `sqlcmd`, use `-i` to pass a SQL file and `-b` to return a nonzero exit code when a SQL error occurs.

## Learning path

| Section | Status |
| --- | --- |
| [01 · SQL Fundamentals](01-SQL-Fundamentals/) | Guided walkthrough complete |
| [02 · SQL Joins](02-SQL-Joins/) | Guided materials and exercises validated |
| [03 · Aggregations](03-Aggregations/) | Guided materials and exercises validated |
| [04 · Subqueries](04-Subqueries/) | Planned |
| [05 · Common Table Expressions](05-CTEs/) | Planned |
| [Window Functions · Day 4](04-Window-Functions/) | Guided materials and exercises validated |
| [07 · Data Cleaning](07-Data-Cleaning/) | Planned |
| [08 · Business Case Studies](08-Business-Case-Studies/) | Planned |
| [09 · Interview Questions](09-Interview-Questions/) | Planned |

**Lokesh Gajendran** · [LinkedIn](https://www.linkedin.com/in/lokesh-gajendran/) · [Portfolio](https://lokeshgajendran28-ship-it.github.io/)
