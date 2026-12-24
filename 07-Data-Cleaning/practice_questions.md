# Day 6 practice exercises

Run [setup](setup.sql) with SQL Server and prefix both table names with `#`. In the [browser Lab](https://lokeshgajendran28-ship-it.github.io/sql-for-data-analytics/#practice), use `raw_payments` and `clean_payments`. Try each query before opening the [separate SQL solutions](solutions.sql).

## Beginner

1. Return ingest ID and raw channel for missing or whitespace-only channels. Order by ingest ID.
2. Return ingest ID and original customer text for deliveries whose normalized ID is C01. Order by ingest ID.
3. Return ingest ID and normalized status for each delivery. Sort by ingest ID.
4. List attempt ID and amount for nonpositive amounts. Order by attempt ID.
5. List attempt ID and currency for non-EUR attempts. Order by attempt ID.
6. Return attempt ID and event day for eligible pending activity. Order by attempt ID.
7. List attempt ID and channel for guest attempts. Order by attempt ID.
8. Return sorted distinct normalized channels.
9. List attempt ID and amount for eligible amounts of at least €90. Sort by amount descending, then ID.
10. Return one row with the smallest and largest eligible amount, in that order.
## Intermediate

11. Count attempts per quality status. Return status and count ordered by status.
12. Return each replay key, first ingestion ID and last ingestion ID. Order by key.
13. Count eligible approved attempts per event day. Return day and count in day order.
14. Return channel and approved EUR volume by channel. Sort by channel.
15. Return identified customer IDs and their distinct eligible transaction counts where the count is at least two. Sort by ID.
16. Return status and total requested eligible EUR for each status. Sort by status.
17. Return channel and average approved eligible EUR amount rounded to two decimals. Sort by channel.
18. Return each event day containing exclusions and its excluded attempt count. Sort by day.
19. Find EUR attempts that were approved but have an unusable amount. Return attempt ID and quality status in ID order.
20. Return channel, eligible decline count and eligible declined requested EUR. Sort by channel.
## Advanced

21. Return transaction ID and decided attempt count for eligible transactions with both an approval and a decline. Sort by ID.
22. Return identified customers with at least two distinct approved eligible transactions. Return ID and count, ordered by ID.
23. Return the percentage of raw deliveries removed as replays, rounded to two decimals.
24. Return day, approved eligible EUR volume, and running approved volume for days containing eligible approvals. Sort by day.
25. Rank known customers by eligible approved volume with DENSE_RANK. Return ID, volume and rank in rank then ID order.
26. Return each channel with eligible attempts and its approval percentage among decided attempts. Preserve NULL if a channel has no decisions. Sort by channel.
27. Find transactions with eligible declines and no eligible approvals. Return sorted transaction IDs.
28. Return known-identity EUR volume, guest EUR volume and guest share rounded to two decimals, using eligible approvals.
29. Return the count of eligible approved attempts beyond the first per transaction, a flag for possible double counting.
30. Reconcile canonical eligible attempts into approved, declined, pending and unknown counts. Return those four counts followed by the residual.
