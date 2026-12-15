# Retail case study · Preparing for the next trading cycle

The retail team needs a year-end review that answers three questions. Can finance trust the sales feed? When did sales move most? Which products and regions deserve a closer look before the next stock plan?

## From import to reporting

I started with the receipt key and compared the raw and clean counts. The raw feed had **633 imported rows**. Three were replays. Keeping the earliest import for each receipt left **630 receipts, 1,476 units and €40,592 in revenue**. The scratch deletion in Q25 reconciles to the clean feed with a **€0 difference**. I then built one row per region per calendar month so a regional reporting gap could appear as a known zero in the fixture.

## What I found and what I would do

| Finding | Action |
| --- | --- |
| Company revenue rose from €2,878 in October to €5,923 in November, up 105.80%. December reached €6,007, and the trailing three-month average ended at €4,936. | Ask buying and operations to review holiday volume and stock cover. The fixture has a deliberately seeded holiday uplift. In production I would compare prior years and promotions before changing the forecast. |
| Home Office contributed €2,089, or 68.60%, of the €3,045 October-to-November lift. Monitor Arm led its category at €12,025 on 185 units. | Review stock cover and supplier lead time for Monitor Arm. Pull margin and availability data before changing the reorder point. |
| South led annual revenue at €13,968. East reached €13,752 and West €12,872. West had zero posted revenue in April and posted €921 in May. | Check store trading and feed completeness for West in April before treating the gap as a demand signal. Report May's euro change and leave the growth percentage blank when the April baseline is zero. |
| Three repeated imports made it into the raw fixture. | Quarantine replayed receipt IDs, record which import survives and compare counts and revenue with the source extract before refreshing the dashboard. |

The analysis measures revenue and units for a single fictional year. It has no cost, stockout, returns or promotional history. Those fields would be needed to assess profitability, lost sales and the drivers of the holiday lift.

[Case study SQL](case_study.sql) · [Actual execution results for C01–C04 and Q25, Q27, Q30](verified_outputs.md)
