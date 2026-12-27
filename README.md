# Zippto Night Owl | Should Zippto expand midnight delivery?

**Nirmal Kaneriya** · Python · SQL Server · Power BI · DAX

Project files include `Zippto_CFO_Memo.pdf`, `Zippto_Night_Owl_Report.pdf` and `Zippto_Answers.sql`.

**Recommendation — Hold expansion and redesign the free-delivery offer.** In its first eight weeks, Night Owl delivered 29,343 orders across four cities and lost ₹6.32 lakh in contribution. Customers did come back. The problem was that each store averaged **32.75 orders per night** and needed **47.22** to cover its costs.

| What management needs to know | Evidence | Decision |
|---|---|---|
| Where are losses concentrated? | Gurugram and Hyderabad generated 35.1% of night orders and 83.8% of the loss. | Test fewer operating nights where staffing costs can actually be avoided. |
| Does free delivery pay for itself? | The waiver increased order frequency by 14.85% and reduced night variable contribution by ₹12.48 per assigned user. | End the blanket waiver after the trial. Test targeted offers against a control group. |
| Can demand close the gap? | The four-week forecast is 14,149 orders against a break-even target of 21,154. | Require evidence of store-level profitability before expanding. |

## 12 business answers

The analysis covers **3 August–22 November 2026**. Unless stated otherwise, results use cleaned, delivered orders placed from **28 September 2026** onward. Night runs from **00:00 inclusive to 04:00 exclusive, IST**. Day covers all other hours. Refunds belong to the original purchase.

The question numbers match the numbered queries in `Zippto_Answers.sql`. Run the shared setup at the top of the script first.

| Query | Business question | Answer |
|---|---|---|
| Q1 | How many orders were delivered across all 16 weeks? | **316,981** |
| Q2 | How do cities rank by net GMV since launch? | 1. Bengaluru ₹32,123,771.74<br>2. Mumbai ₹29,164,027.49<br>3. Gurugram ₹17,017,372.66<br>4. Hyderabad ₹16,815,852.52 |
| Q3 | What share of deliveries were night orders? | **16.89%** · 29,343 of 173,726 |
| Q4 | What was the average gross order value? | Night ₹475.08 · Day ₹575.30 |
| Q5 | What share arrived within the promised minutes? | Night 80.31% · Day 66.58% |
| Q6 | What was contribution margin per delivered order? | Night **−₹21.52** · Day **+₹97.17** |
| Q7 | Which city lost the most per night order? | **Hyderabad, −₹52.14** |
| Q8 | What share of night customers placed at least two night orders? | **85.72%** · 7,687 of 8,968 |
| Q9 | What share of GMV was refunded? | Night 2.72% · Day 1.81% |
| Q10 | How many duplicate order rows were removed? | **3,702** excess copies |
| Q11 | How many raw rows had UTC timestamps? | **102,224** |
| Q12 | How many night orders did each group place per assigned user? | Free delivery **0.746706** · Control **0.650129** · Lift **+14.85%** |

## Why the economics matter

The cost sheet assigns 22% of merchandise value after discounts to goods margin. Delivery fees add revenue. Rider costs depend on the hour, and packaging costs ₹7 per order.

```text
Net GMV               = GMV − refunds
Variable contribution = 0.22 × (GMV − discounts) + delivery fees − rider costs − packaging
Night contribution    = night variable contribution − ₹2,300 × enabled store-nights
CM per order          = contribution ÷ delivered orders
```

The calculation charges 16 enabled stores for all 56 nights, including any nights with zero orders. That produces **896 store-nights** and **₹2,060,800** in fixed costs. Each night order generated ₹48.71 before fixed costs, but its share of those costs averaged ₹70.23.

| City | Night orders | Contribution per order | Fixed costs recovered |
|---|---:|---:|---:|
| Bengaluru | 10,070 | −₹1.77 | 96.54% |
| Mumbai | 8,973 | −₹9.41 | 83.61% |
| Gurugram | 5,239 | −₹50.65 | 48.49% |
| Hyderabad | 5,061 | −₹52.14 | 48.78% |

**Refund sensitivity.** The main calculation follows the supplied cost sheet. Deducting refunds from the goods-margin base as well changes night contribution to −₹24.36 per order and day contribution to +₹94.88. Under that assumption, even the one store with positive contribution turns negative.

**Delivery performance.** Night customers received a 15-minute promise, compared with 10 minutes during the day. Night deliveries met their promise more often, yet took longer on average, at 12.51 minutes versus 9.12 minutes.

## What the experiment established

The randomized trial assigned 42,000 customers to two groups. All assigned customers count in the denominator, including people who never ordered.

| Group | Assigned users | Night orders | Orders per user | Night variable CM per user |
|---|---:|---:|---:|---:|
| Control | 20,902 | 13,589 | 0.650129 | ₹40.30 |
| Free delivery | 21,098 | 15,754 | 0.746706 | ₹27.82 |

Using unrounded group rates, the waiver increased frequency by **14.85%**. Weekly lift fell from 36.57% in week 1 to −0.03% in week 8. The estimated decrease in night variable contribution was **₹12.48 per assigned user** (95% confidence interval for the effect, −₹14.16 to −₹10.80).

After Holm correction across four primary outcomes, the frequency increase and margin decrease remained statistically significant. The evidence for changes in conversion and average order value was inconclusive.

The estimated **₹2.63 lakh** reduction in night variable contribution compares the treatment group with its estimated outcome without the waiver. Adding it to the observed network loss would double count the effect. The trial evaluates the fee waiver. It cannot establish what would have happened without the Night Owl launch.

## Did customers build a habit?

- **85.72%** of night adopters placed another night order at some point during the observation window.
- **31.47%** returned in the fourth week after adoption, based on 2,359 returns among the 7,496 customers with sufficient follow-up.
- Daytime orders per customer changed by −0.0148 among adopters and +0.0382 among non-adopters. Customers chose whether to order at night, so this comparison is descriptive. The business case assumes no incremental daytime sales.

## Four-week demand outlook

The forecast covers **23 November–20 December 2026** and holds the store network, fee policy and unit economics constant.

| Forecast metric | Result |
|---|---:|
| Selected model | Simple exponential smoothing |
| Average orders per night | 505.34 |
| Four-week demand | 14,149 orders |
| Illustrative 80% range | 13,996–14,303 orders |
| Four-week break-even target | 21,154 orders |
| Expected shortfall | 7,005 orders |
| Projected contribution | **−₹3.41 lakh** |

Exponential smoothing had the lowest weighted absolute percentage error (WAPE) among five models across four rolling seven-night tests, at **3.25%**. A single 28-night holdout returned 2.95% WAPE. With only 56 nights of history and four weekly error blocks for simulation, the range is illustrative. It does not capture a change in pricing or operating strategy.

## Data preparation and validation

| Processing stage | Rows remaining |
|---|---:|
| Raw transactions | 340,249 |
| Remove 3,702 duplicate copies | 336,547 |
| Exclude 900 unique test transactions | 335,647 |
| Consolidate 10,005 refund adjustments into original orders | 325,642 |
| Exclude 8,661 cancellations from delivery metrics | **316,981** |

UTC timestamps were converted to IST before assigning dates and night hours. The conversion changed 17,710 raw night classifications. Refund consolidation preserved ₹179,631,206.20 in delivered GMV and ₹3,374,553.45 in refunds, leaving **₹176,256,652.75 in net GMV** across all 16 weeks.

Of 275 refunds above the discounted basket value, 196 also exceeded estimated payment. Both counts remain flagged for review. They overlap and should not be added together.

## Reproduce the analysis

**Tools used:** Python and pandas for preparation and checks, SQL Server and SSMS for business queries, Python for inference and forecasting, and Power BI with Power Query and DAX for reporting.

### Run the 12 business queries

1. Obtain the authorized cleaned extracts listed below. The repository excludes customer-level and transaction-level records.
2. Place the four CSV files in a directory readable by the SQL Server service account. Preserve the original column order and header row.
3. Open `Zippto_Answers.sql` in SSMS with SQL Server 2017 or later on Windows. Set `@folder` to the extract directory, including the trailing backslash. The script uses `BULK INSERT` and requires bulk import permission.
4. Run the entire script in one session. It creates temporary tables, validates key counts and returns Q1–Q12 followed by the refund sensitivity calculation.

| Required file | Use |
|---|---|
| `orders_cleaned.csv` | Delivered orders, IST timestamps, amounts and service times |
| `stores_cleaned.csv` | Enabled stores and city-level fixed costs |
| `experiment_assignment_cleaned.csv` | Complete assignment roster, including non-buyers |
| `orders_quality_audit.csv` | Raw-stage audit counts for Q10 and Q11 |

The SQL script covers the 12 answers. The report documents the additional statistical tests, retention analysis and forecasting assumptions. The reported benchmarks were checked in Python against the source extracts.

## Power BI report guide

| Page | What to investigate |
|---|---|
| Executive Overview | How large is night demand and how far is it from break-even? |
| Unit Economics | Which costs turn positive variable contribution into a loss? |
| City & Stores | Which cities and stores warrant a pilot? |
| Experiment | Did the delivery-fee waiver improve economics? |
| Customers | How do repeat purchases differ from cohort retention? |
| Forecast | Can expected demand cover the current store network? |
| Data Quality | How do raw transactions reconcile to delivered orders? |

## AI assistance and analyst judgment

AI assisted with drafting SQL, Python checks, DAX and documentation. One early floating-point check flagged 276 refunds above discounted basket value. In one order, ₹258.71 minus ₹38.81 exactly equalled the ₹219.90 refund. Rechecking in integer paise removed the false positive and reduced the count to **275**. The audit records the correction and retains the 275 genuine exceptions for review.
