# Interest Rate Swap Lifecycle: where post-trade work happens

**Dashboard:** [Interest Rate Swap Lifecycle (Data Studio)](https://datastudio.google.com/reporting/4335eff5-7537-4388-a716-982f17711080)
**Stack:** BigQuery · dbt · Data Studio (the same marts would feed Looker in production)

## The question

> How does the lifecycle of interest rate swaps differ across product types, clearing and trading venue, and what might that mean for OSTTRA and post-trade processing?

A trade does not end when it is executed. After execution it can be modified, corrected, cancelled as an error or terminated. Each of those events is work for someone in post-trade: confirming, matching, reconciling and fixing. This project uses public US swap data to find **which trades generate that work**, because that is where post-trade services create the most value.

## Data

- **Source:** DTCC Public Price Dissemination, CFTC cumulative reports, rates asset class.
- **Scope:** new trades reported 31 Jul to 30 Sep 2026, followed for 30 days after execution. Every report from 31 Jul to 31 Oct is used, so each trade has a full 30-day window.
- **Size:** 1,529,316 report rows, resulting in 737,112 new trades.
- **Key idea:** every row is a *report*, not a trade. Follow-up reports (modifications, corrections, errors, terminations) point back to the original trade through `original_dissemination_identifier`. Linking them gives each trade a lifecycle.

## Key findings

**1. Off-venue trades create most of the follow-up work.**
Off-venue trades are **19.2%** of new trades but generate **69.3%** of all follow-up events in the first 30 days. They are corrected (correction or error report) in **19.8%** of cases, against **3.1%** for on-venue trades.

**2. The venue gap holds for the same product and clearing status.**
Comparing like with like (corrected within 30 days, on venue → off venue):

| Segment | On venue | Off venue |
|---|---|---|
| Fixed-Float · Cleared | 2.6% | 13.9% |
| OIS · Cleared | 2.6% | 18.1% |
| Fixed-Float · Uncleared | 7.3% | 23.0% |
| OIS · Uncleared | 24.1% | 37.0% |

Venue explains more than product or clearing alone.

**3. Uncleared off-venue trades have the highest correction rates.** OIS uncleared off venue is corrected in 37.0% of cases.

Background: **88.6%** of all new trades have no follow-up event at all within 30 days. The work is concentrated in a minority of the flow.

> Error claims use the correction rate (correction + error reports). Workload claims use all follow-up events. Modifications are normal business events, not mistakes.

## What this might mean for OSTTRA (hypotheses)

These are hypotheses for discussion, based on market data rather than OSTTRA's own data.

1. **The value of confirmation and processing services is concentrated in off-venue flow.** That is where most follow-up events and most corrections occur.
2. **Product:** capturing bilateral, off-venue trades digitally and as early as possible should reduce corrections downstream.
3. **Commercial:** firms that trade a lot off venue (for example swaptions, which are mostly off venue, and basis swaps) are the natural target for processing and reconciliation services.
4. **Bundling:** uncleared off-venue trades need confirmation, reconciliation and margin processes. Offering these together fits where the work is.
5. **On-venue cleared flow** has little correction work. The focus there is defending existing connectivity rather than growth.
6. **Next step:** compare these patterns with OSTTRA's internal client data to quantify the value of its services.

### Assumptions behind the hypotheses

| Assumption | Why it matters |
|---|---|
| More corrections imply more demand for post-trade services | Links the data to commercial value |
| Off-venue trades are more often captured manually | Plausible reason for the higher correction rate |
| Uncleared trades require reconciliation and margin | Supported by regulation (EMIR risk mitigation, CFTC §23.502 portfolio reconciliation) |
| Modifications are workload, not errors | Keeps error claims and workload claims separate |
| US (CFTC) patterns are representative of other markets | The data only covers US-reported trades |
| The period is representative | Only two months of new trades are analysed |

## Limitations

- **US-only and anonymous data:** CFTC-reported trades, with no counterparty information.
- **Count-based measures:** notionals are capped (values ending in `+`), so the analysis counts trades and events rather than summing notionals.
- **Unknown values:** venue is unknown for 2.4% of trades and clearing for 0.4%. Cleared status `I` means *intended to clear*.
- **Compression is barely visible** in this data.
- **Time window:** only trades reported 31 Jul to 30 Sep are followed, for 30 days each. 37% of follow-up events in the raw data refer to trades executed before the window and are excluded.
- **Linking:** 4% of linked events point to another follow-up event rather than the original trade.
- **Swaption tenor** is the option's own tenor, not the underlying swap's tenor.
- **What a correction shows:** a correction shows that reported data was corrected, not which field changed or why.
- **Association, not causation.**

## How it is built

```
DTCC zip files ─► prepare.py ─► bq load ─► raw.rates_trades
                                              │
                                     dbt (BigQuery)
                    staging ─► intermediate ─► marts ─► Data Studio
```

**ELT:**
- **Extract:** daily cumulative files downloaded from DTCC.
- **Load:** `ingestion/prepare.py` checks that all files have identical headers, adds the report date from the filename and builds the schema. `bq load` then loads everything into `raw.rates_trades` as strings.
- **Transform:** dbt.

**dbt models:**

| Layer | Model | What it does |
|---|---|---|
| staging (view) | `stg_rates_trades` | Renames, casts types, cleans notionals, flags capped notionals |
| intermediate (view) | `int_trades` | One row per new trade, with product type, clearing group, venue group and tenor |
| intermediate (view) | `int_trade_events` | Follow-up events linked to their trade, with days after trade |
| marts (table) | `mart_trade_lifecycle` | One row per trade with its 30-day event counts and flags |
| marts (table) | `mart_lifecycle_by_segment` | Rates and market shares by product × clearing × venue |

**Tests:**
- **Generic tests:** `unique`, `not_null`, `accepted_values` and `relationships`.
- **Singular tests:**
  - no negative days after trade
  - segment totals equal the trade count
  - segments are unique

`analyses/` contains the SQL behind each finding. Run them with `dbt show --select <name>`.

## How it would update continuously

Real-time is not needed: post-trade lifecycle questions are answered on a daily cycle. In production:

1. **Airflow, nightly:** download the new DTCC files and load them into the raw table.
2. **`dbt build`:** runs all models and tests. If a test fails, the dashboard is not refreshed with bad data.
3. **The dashboard reads the marts directly,** so it always shows the latest build.

At larger scale, the trade and event models would become **incremental** models that only process new report dates, partitioned by date.

The fixed date window in `int_trades` would become dynamic: the latest report date minus 30 days, set as a dbt variable.

## Dashboard

The dashboard is built in **Data Studio** (formerly Looker Studio), reading directly from the dbt mart tables in BigQuery. In a production setup at OSTTRA, the same mart tables would feed **Looker**.

Pages:
1. **Market overview:** volume by week and venue mix by product.
2. **Where the work is:** share of trades compared with share of follow-up events, and correction rate by venue.
3. **Like for like:** correction rate and events per trade, on venue vs off venue, within the same product and clearing status.

The charts below are generated from the same mart tables (`docs/charts.py`), so the findings stay visible even if the dashboard's data source is offline.

![Where the work is](docs/1_where_the_work_is.png)
![Corrected by venue](docs/2_corrected_by_venue.png)
![Like for like](docs/3_like_for_like.png)

## Run it yourself

```bash
python -m venv dbt-env && source dbt-env/bin/activate
pip install dbt-bigquery
# set up ~/.dbt/profiles.yml (profile: swap_post_trade, BigQuery, OAuth)
dbt build
```
