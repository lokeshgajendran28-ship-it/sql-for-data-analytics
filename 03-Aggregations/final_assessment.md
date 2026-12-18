# Independent assessment

**Status: Pending learner completion.**

Use `setup.sql` as the data source. Work in a new SQL session and save your answers in your own SQL file. Capture each result and write a short explanation of your approach. Attempt all questions independently before consulting the worked material.

1. For each status, return all orders, orders with known customer IDs and the percentage with a known customer ID.
2. Find regions that had at least two completed orders during February–April 2026. Return all-order and completed-order counts within that period.
3. For each category, compare completed revenue against the known line value tied to pending orders.
4. Calculate monthly completion rate and AOV for every reporting month. Explain the denominators and missing values.
5. Produce completed order counts for region and month, subtotals by region, and a grand total. Flag rows that represent totals and label unknown regions.
6. Identify the biggest known customer purchase in each region and return all orders tied for that amount.
7. Reconcile completed revenue to the raw import feed. Quantify the difference before replay removal and list the keys responsible.
8. Add a June row and a completed order with no line details within your session. Rebuild the order facts from the modified headers, then flag the issue and explain its effect on AOV. Rerun setup afterwards to reset your session.
9. Write three sentences for a retail manager. Give one monthly finding, one category or regional comparison, and one limitation.
10. Record a 90-second explanation of how you ensure revenue, AOV and subtotals use the correct grain.

For review, submit your SQL, captured output, written summary and either your recording or a transcript. Review criteria include correct grain and filters, readable queries, defined denominators, reconciliation evidence and clear spoken English.
