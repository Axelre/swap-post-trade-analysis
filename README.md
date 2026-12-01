# Interest rate swap lifecycle: where the post-trade work is

Dashboard: [Interest Rate Swap Lifecycle](https://datastudio.google.com/reporting/4335eff5-7537-4388-a716-982f17711080)
Stack: BigQuery, dbt, Data Studio

## Summary

OSTTRA's value proposition is to take cost and risk out of what happens to a trade after execution: confirmation, reconciliation, margin and optimisation. The value of those services should therefore be greatest where post-trade work actually arises. That raises the question this analysis sets out to answer:

> Which interest rate swap trades keep generating post-trade work after execution, and where in the market does OSTTRA's offering therefore create the most value?

Post-trade work in US interest rate swaps is concentrated in a small share of trades. Off-venue trades make up 19.2% of new trades but generate 69.3% of all follow-up events within 30 days, and they are corrected far more often than on-venue trades (19.8% against 3.1%). The gap holds within the same product and clearing status, so it is not explained by product mix alone. For OSTTRA this points to off-venue and uncleared flow as the segment where confirmation, reconciliation and margin services carry the most value, and where the combined offering is easiest to justify.

The recommended next step is to compare OSTTRA's own coverage of off-venue and uncleared flow with the market picture here. OSTTRA's internal data only shows the trades that already run through its services, while the public data covers the whole US market, including firms that are not yet clients. Segments where the share of post-trade work is high but OSTTRA's coverage is low are where Connect, Resolve and Margin have the most room to grow, since that is where firms spend the most effort fixing trades after execution without OSTTRA's help. The same figures could also support OSTTRA's value proposition in sales conversations with prospective clients.

## 1. Objective

The analysis asks how the lifecycle of interest rate swaps differs by product, clearing status and execution venue, and what those differences imply for OSTTRA's post-trade services.

A trade does not end at execution. It can be modified, corrected, cancelled as an error or terminated, and each of those events is work for operations teams: confirming, matching, reconciling and fixing. Locating where that work arises indicates where post-trade services create value.

OSTTRA provides that infrastructure for OTC markets across a network of more than 2,000 counterparties. Its product families cover trade confirmation and processing (OSTTRA Connect, formerly MarkitWire and TradeServ), portfolio and reporting reconciliation (OSTTRA Resolve), margin (OSTTRA Margin), analytics (OSTTRA Calculate), and portfolio compression and risk optimisation (OSTTRA Reduce, Rebalance and Reset). The findings below are read against that offering.

## 2. Data

The source is DTCC's public price dissemination data for the CFTC, rates asset class. All cumulative daily reports from 31 July to 31 October 2026 were loaded, 1,529,316 report rows in total.

Each row is a report, not a trade. New trades were separated from follow-up reports, and follow-up reports were linked to their original trade through `original_dissemination_identifier`. The study population is the 737,112 new trades executed between 31 July and 30 September 2026. Each trade is observed for 30 days after execution, which the reporting window covers in full.

## 3. Method

Trades are segmented by product type, clearing status (cleared, uncleared) and execution venue (on venue, off venue).

Two measures are used, and they answer different questions:

- Workload: all follow-up events within 30 days (modifications, corrections, error cancellations and terminations). Used for statements about how much post-trade activity a segment generates.
- Correction rate: the share of trades with at least one correction or error report within 30 days. Used for statements about data quality and errors. Modifications and terminations are normal business events and are excluded here.

To test whether the venue effect is a product mix effect, correction rates are compared within the four largest segments that appear both on and off venue: fixed-float and OIS, cleared and uncleared.

## 4. Findings

4.1 Most trades generate no follow-up work. 88.6% of new trades have no follow-up event within 30 days.

4.2 Off-venue trades generate most of the workload. They account for 19.2% of new trades and 69.3% of follow-up events.

4.3 Off-venue trades are corrected far more often. The correction rate is 19.8% off venue against 3.1% on venue.

4.4 The venue gap persists within the same product and clearing status. Cleared fixed-float swaps are corrected in 2.6% of cases on venue and 13.9% off venue. Cleared OIS shows 2.6% against 18.1%. Among uncleared trades, fixed-float shows 7.3% against 23.0% and OIS 24.1% against 37.0%. Venue explains more of the variation than product or clearing status alone.

4.5 Uncleared off-venue OIS is the most correction-intensive segment, with 37.0% of trades corrected within 30 days.

![Where the work is](docs/1_where_the_work_is.png)
![Corrected by venue](docs/2_corrected_by_venue.png)
![Like for like](docs/3_like_for_like.png)

## 5. Implications for OSTTRA

The data is anonymous US market data and does not show which firms or platforms handle the flow. The implications below are therefore hypotheses to test against OSTTRA's own data.

5.1 Confirmation value sits in off-venue flow. Trades executed on a SEF and sent directly to clearing largely arrive clean. Bilateral, off-venue trades keep changing after execution, which is the flow OSTTRA Connect for Rates (formerly MarkitWire) serves. Market sizing for confirmation and processing should weight off-venue volume and its correction rate rather than total swap volume, since a fifth of trades produce more than two thirds of follow-up events.

5.2 Corrections indicate reconciliation demand. A correction report means data already reported was wrong and had to be fixed, typically after a break was found downstream. The existing link between Connect and OSTTRA Resolve for portfolio and reporting reconciliation addresses this directly. The highest return on adoption is likely among firms with large volumes of uncleared, off-venue OIS, where more than a third of trades are corrected.

5.3 Uncleared flow supports a combined offering. Uncleared trades require counterparty portfolio reconciliation (CFTC §23.502, EMIR) and margining under the uncleared margin rules, and they show the highest correction rates. Clients with significant uncleared flow need Connect, Resolve and Margin together, which makes this the natural segment for selling the services as one package.

5.4 Swaptions are a priority segment. Swaptions are executed mostly off venue (dashboard page 1), so firms active in them are likely to carry a higher post-trade load per trade than firms trading vanilla swaps on SEFs.

5.5 On-venue cleared flow is a retention market. Low correction rates leave less operational pain to address. The priority there is maintaining connectivity to venues and clearing houses rather than growth.

5.6 Market structure is a risk to monitor. A continued shift towards on-venue execution and clearing would reduce lifecycle work per trade. The monthly off-venue share is a simple leading indicator for the processing business.

## 6. Limitations

- Coverage: US-reported trades only, with no counterparty information.
- Notionals: public notionals are capped, so the analysis counts trades and events rather than summing notional.
- Missing values: venue is unknown for 2.4% of trades and clearing status for 0.4%. Cleared status `I` means intended to clear.
- Time window: two months of new trades. 37% of follow-up events in the raw data refer to trades executed before the window and are excluded.
- Linking: about 4% of linked events point to another follow-up report rather than the original trade.
- Interpretation: a correction shows that reported data was changed, not which field or why. Compression is barely visible in this data.
- Causality: the results show association, not causation. Manual trade capture off venue is a plausible mechanism but cannot be tested with this data.

## 7. Next steps

- Compare OSTTRA's coverage by segment with each segment's share of post-trade work in the market (dashboard page 2), to find segments with high workload and low coverage.
- Extend the window to at least twelve months to test whether the patterns are stable.
- Add EU and UK trade repository data to test whether the venue effect holds outside the US.
- Track the off-venue share monthly as an input to market sizing.

## Appendix: how the analysis is built

Daily DTCC files are validated and prepared by `ingestion/prepare.py` and loaded into BigQuery with `bq load`. Transformation is done in dbt in three layers. The staging model cleans and types the raw reports. The intermediate models produce one row per new trade and one row per follow-up event linked to its trade. The marts hold one row per trade with its 30-day lifecycle, and a summary by product, clearing status and venue that feeds the dashboard.

Tests cover keys, accepted values and relationships, plus custom checks: no negative days after trade, segment totals equal the trade count, and segments are unique. The SQL behind each finding is in `analyses/` and runs with `dbt show --select <name>`.

In production the pipeline would run nightly, for example in Airflow: load the day's files, run `dbt build`, and refresh the dashboard only if tests pass. The trade and event models would become incremental and the date window a dbt variable. Daily refresh matches the decision cycle; lifecycle statistics are not needed in real time.

The dashboard uses Data Studio. In production the same marts would feed Looker. The charts in this report are generated from the marts by `docs/charts.py` and remain available if the BigQuery sandbox data expires.

To run:

```bash
python -m venv dbt-env && source dbt-env/bin/activate
pip install dbt-bigquery
# add ~/.dbt/profiles.yml (profile: swap_post_trade, BigQuery, OAuth)
dbt build
```
