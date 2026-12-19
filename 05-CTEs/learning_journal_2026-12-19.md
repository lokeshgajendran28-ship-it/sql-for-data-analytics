# Learning journal · 19 December 2026

The guided work started with the grain of each report. An average of completed orders answers a different question from an average of customer totals. Building the customer roster first made it possible to measure spend across all six registered customers, including those with zero completed spend.

A guest order is the simplest way to see the NULL trap. The guest has a NULL customer ID, so a plain NOT IN can filter out every unmatched customer. The existence check compares order IDs through the customer relationship without relying on a NULL-free subquery.

The monthly report starts from the calendar. March and May stay in the report at €0, and April has no growth percentage because March revenue is zero. Recursive practice used employee reporting relationships and a depth guard.

The guided materials, browser practice and engine results are linked from the [module README](README.md). The independent assessment remains pending learner completion.
