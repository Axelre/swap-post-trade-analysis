# Interest rate swap lifecycle: where the post-trade work is

I built this as a portfolio project for a Junior Data Analyst application at OSTTRA. I wanted to answer one question with public data: which swap trades keep generating work after they are executed, and what does that say about where OSTTRA's services matter most?

Dashboard: [Interest Rate Swap Lifecycle](https://datastudio.google.com/reporting/4335eff5-7537-4388-a716-982f17711080)
Built with BigQuery, dbt and Data Studio.

## What I looked at

The data is DTCC's public CFTC reports for rates, from 31 July to 31 October 2026. That is 1,529,316 report rows. A report is not the same thing as a trade, so the first job was to separate new trades from the reports that come after them: modifications, corrections, error cancellations and terminations. Follow-up reports point back to the original trade, which let me rebuild a 30-day lifecycle for each of the 737,112 new trades executed between 31 July and 30 September.

## What I found

Most trades are quiet. 88.6% have no follow-up event at all in their first 30 days. The work sits in a small part of the market, and that part is mostly off venue.

Off-venue trades are 19.2% of new trades but account for 69.3% of all follow-up events. They are also corrected much more often: 19.8% of off-venue trades get a correction or error report within 30 days, against 3.1% on venue.

My first thought was that this was a product mix effect, since swaptions and uncleared trades are mostly executed off venue. So I compared trades with the same product and clearing status. The gap is still there. Cleared fixed-float swaps are corrected 2.6% of the time on venue and 13.9% off venue. For cleared OIS it is 2.6% against 18.1%. Uncleared trades are worse on both sides, and uncleared OIS executed off venue is the worst segment I found, with 37.0% corrected within 30 days.

When I talk about errors I only count corrections and error reports. Modifications and terminations are normal business, so they only count towards workload.

![Where the work is](docs/1_where_the_work_is.png)
![Corrected by venue](docs/2_corrected_by_venue.png)
![Like for like](docs/3_like_for_like.png)

## Why this matters for OSTTRA

What follows are hypotheses. The data is anonymous US market data, not OSTTRA's own, so it shows where the work is but not who does it or which platform it runs through.

The value of confirmation sits in the off-venue flow. Trades executed on a SEF and sent straight to clearing mostly arrive clean. The bilateral trades are the ones that keep changing after execution, and that is the flow OSTTRA Connect for Rates (formerly MarkitWire) is built for. If I were sizing the market for confirmation and processing, I would look at off-venue volume and its correction rate rather than total swap volume, because a fifth of the trades produce more than two thirds of the follow-up events.

Corrections are a reconciliation problem. A correction report in SDR data means something that had already been reported was wrong and had to be fixed. Each one is a break that somebody found, often days later. OSTTRA already links trades confirmed in Connect to Resolve for portfolio and reporting reconciliation. The data suggests where that link is worth the most: clients with a lot of off-venue, uncleared OIS, where more than a third of trades get corrected.

Uncleared trades need several services at once. They have to be reconciled with the counterparty (CFTC §23.502, EMIR) and margined under the uncleared margin rules, and they are also the segment with the highest correction rates. A client with a lot of that flow needs Connect, Resolve and Margin together, so that is where selling the combined offering makes most sense.

Swaptions look like a clear target segment, since they trade mostly off venue (page 1 of the dashboard). Firms that are active in them probably carry more post-trade work per trade than firms trading vanilla swaps on SEFs.

On-venue cleared flow is more about defending than growing. Corrections there are rare, so there is less pain to solve. What matters is staying connected to the venues and clearing houses.

There is also a risk worth watching. If more flow moves on venue and into clearing over time, the amount of lifecycle work per trade should fall. Tracking the off-venue share month by month would be a simple early indicator for the processing business.

The obvious next step would be to put OSTTRA's own client data next to this: which clients and segments already go through Connect, and how their break rates compare with the market numbers here.

## What the data can't tell me

It is US-reported data only, and it is anonymous, so there are no counterparties. Notionals are capped in the public reports, so I counted trades and events instead of summing notional. Venue is unknown for 2.4% of trades and clearing status for 0.4%, and cleared status `I` means "intended to clear".

The window is two months of new trades. 37% of the follow-up events in the raw data belong to trades executed before the window, so they are left out. About 4% of linked events point to another follow-up report instead of the original trade. A correction tells me that something was fixed, not which field or why. Compression barely shows up in this data at all.

Finally, this is association, not causation. I can't say that executing off venue causes corrections, only that the two go together. More manual trade capture is a plausible explanation, but I can't test it with this data.

## How it's built

The daily DTCC files are checked and prepared by `ingestion/prepare.py` and loaded into BigQuery with `bq load`. Everything after that happens in dbt. A staging model cleans and types the raw reports. Two intermediate models build one row per new trade and one row per follow-up event linked to its trade. Two marts feed the dashboard: one row per trade with its 30-day lifecycle, and a summary by product, clearing and venue.

The tests cover keys, accepted values and relationships, plus a few of my own: no negative days after trade, segment totals that add up to the trade count, and unique segments. The SQL behind each finding is in `analyses/` and can be run with `dbt show --select <name>`.

If this ran in production I would schedule it nightly, for example with Airflow: load the day's files, run `dbt build`, and only refresh the dashboard if the tests pass. The trade and event models would become incremental, and the fixed date window would become a dbt variable. Daily is enough here, since nobody needs lifecycle statistics in real time.

The dashboard is in Data Studio because it is free. At OSTTRA the same marts would feed Looker. The charts in this README are generated from the marts by `docs/charts.py`, so they stay even if the BigQuery sandbox data expires.

## Running it

```bash
python -m venv dbt-env && source dbt-env/bin/activate
pip install dbt-bigquery
# add ~/.dbt/profiles.yml (profile: swap_post_trade, BigQuery, OAuth)
dbt build
```
