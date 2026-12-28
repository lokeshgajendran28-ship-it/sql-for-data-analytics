# Day 7 interview questions

## 01. Why aggregate lines and payment events before joining them?

Two lines joined to two payment events create four rows. Summing each source at order level first keeps both totals accurate.

## 02. When should you use order date and payment date?

Use order date for order activity and payment date for cash movement. The two dates can fall in different months.

## 03. Why can authorized payments be left out of cash totals?

An authorization reserves funds. The capture records collected funds.

## 04. How should refunds appear in a cash report?

Subtract refunds from cash on the date they post. Retain the original capture so both events can be traced.

## 05. Why publish both gross captures and net cash?

Gross captures show how much was collected. Net cash shows what remains after refunds.

## 06. How do you handle a matched order with no payments?

Keep the order through a left join and show zero captured cents. A fulfilled order with zero capture goes to the review queue.

## 07. Where do payment events without an order belong?

Keep them in ledger totals and list them as unmatched. They still move cash while the matching team investigates.

## 08. How should guest orders affect a customer report?

Count guest orders in sales totals. Keep them out of unique customer counts because there is no stable customer ID.

## 09. Can category order counts be added together?

An order can contain several categories, so adding their counts can count the same order more than once.

## 10. Why label a report with its cutoff?

Late captures and refunds can change what you see. An explicit cutoff makes the report reproducible.
