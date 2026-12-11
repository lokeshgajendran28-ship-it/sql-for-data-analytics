# Day 1 · Practice exercises

Use the `RetailSalesTraining` database. Run these tasks in order. For the main table, write read-only queries so the seed data stays available for comparison.

1. **Create and insert.** Create a session-local table named `#PracticeSale` with `ProductName`, `Quantity` and `UnitPriceEUR`. Insert two sale lines, then display them with a calculated line value. Use `Wireless Mouse` (2 units at €24.90) and `USB-C Hub` (1 at €39.50).
2. **Select and filter.** From `dbo.SaleLine`, list the ID, sale date, product and quantity for Dublin lines dated on or after 7 January 2026. Sort by date and then line ID.
3. **Order by calculated value.** List the ID, product and line value for each display sale. Sort by line value from highest to lowest, using ID as the tie-breaker.
4. **Group rows.** For each category, show the number of sale lines, total units and gross sales. Sort by gross sales from highest to lowest.
5. **Filter groups.** Return only cities with gross sales of at least €300. Show city and gross sales, highest first.
6. **Combine row and group filters.** Find cities with at least four accessory units. Show only the city and total accessory units, highest first.

[Separate solutions](Day-01-solutions.sql)
