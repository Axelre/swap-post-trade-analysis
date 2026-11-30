import os
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from google.cloud import bigquery

out = os.path.expanduser("~/swap-post-trade-analysis/docs")
os.makedirs(out, exist_ok=True)
client = bigquery.Client(project="swap-post-trade-analysis", location="europe-north2")
T = "`swap-post-trade-analysis.dbt_marts.mart_lifecycle_by_segment`"

NAVY, GREY, LIGHT, TEXT, MUTED = "#1F3A5F", "#AEBBC9", "#E1E5EA", "#1F2933", "#5F6B7A"
plt.rcParams.update({"font.family": "DejaVu Sans", "axes.spines.top": False,
                     "axes.spines.right": False, "axes.edgecolor": "#C9D1DA",
                     "axes.labelcolor": MUTED, "xtick.color": MUTED, "ytick.color": MUTED})

def finish(fig, ax, title, subtitle, name):
    fig.text(0.06, 0.95, title, fontsize=15, fontweight="bold", color=TEXT, ha="left")
    fig.text(0.06, 0.90, subtitle, fontsize=10, color=MUTED, ha="left")
    fig.text(0.06, 0.02, "Source: DTCC Public Price Dissemination, CFTC cumulative rates reports. "
             "New trades reported 31 Jul to 30 Sep 2026, followed for 30 days. Modelled with dbt in BigQuery.",
             fontsize=7.5, color=MUTED, ha="left")
    ax.yaxis.set_major_formatter(matplotlib.ticker.PercentFormatter(1.0, decimals=0))
    ax.grid(axis="y", color="#EEF1F4")
    ax.set_axisbelow(True)
    fig.subplots_adjust(top=0.80, bottom=0.16, left=0.08, right=0.97)
    fig.savefig(f"{out}/{name}.png", dpi=200)
    plt.close(fig)
    print("saved", name)

def label(ax, bars, fmt="{:.1%}"):
    for b in bars:
        ax.annotate(fmt.format(b.get_height()), (b.get_x() + b.get_width() / 2, b.get_height()),
                    ha="center", va="bottom", fontsize=9, color=TEXT, xytext=(0, 3), textcoords="offset points")

# 1. Share of trades vs share of follow-up events, by venue
v = client.query(f"""
select venue_group, sum(trades) trades, sum(events) events, sum(corrected_trades) corrected
from {T} group by venue_group
""").to_dataframe()
v["share_trades"] = v.trades / v.trades.sum()
v["share_events"] = v.events / v.events.sum()
v["corrected_rate"] = v.corrected / v.trades
order = ["Off-venue", "On-venue", "Unknown"]
v = v.set_index("venue_group").loc[order]
fig, ax = plt.subplots(figsize=(9, 5))
x = range(len(order)); w = 0.38
b1 = ax.bar([i - w / 2 for i in x], v.share_trades, w, color=GREY, label="Share of new trades")
b2 = ax.bar([i + w / 2 for i in x], v.share_events, w, color=NAVY, label="Share of follow-up events (30 days)")
label(ax, b1); label(ax, b2)
ax.set_xticks(list(x)); ax.set_xticklabels(order)
ax.legend(frameon=False, loc="upper right", fontsize=9)
finish(fig, ax, "Off-venue trades: 19% of new trades, 69% of follow-up events",
       "Share of all new trades and of all follow-up events (modifications, corrections, errors, terminations)",
       "1_where_the_work_is")

# 2. Corrected within 30 days, by venue
fig, ax = plt.subplots(figsize=(9, 5))
bars = ax.bar(order, v.corrected_rate, 0.55, color=[NAVY, GREY, LIGHT])
label(ax, bars)
finish(fig, ax, "Off-venue trades are corrected six times as often",
       "Share of new trades with a correction or error report within 30 days",
       "2_corrected_by_venue")

# 3. Like for like
s = client.query(f"""
select concat(product_type, ' · ', clearing_group) segment, venue_group,
       sum(corrected_trades) / sum(trades) corrected_rate
from {T}
where product_type in ('OIS', 'Fixed-Float') and clearing_group in ('Cleared', 'Uncleared')
  and venue_group in ('On-venue', 'Off-venue')
group by 1, 2
""").to_dataframe()
p = s.pivot(index="segment", columns="venue_group", values="corrected_rate")
p = p.loc[["Fixed-Float · Cleared", "OIS · Cleared", "Fixed-Float · Uncleared", "OIS · Uncleared"]]
fig, ax = plt.subplots(figsize=(9, 5))
x = range(len(p)); w = 0.38
b1 = ax.bar([i - w / 2 for i in x], p["On-venue"], w, color=GREY, label="On venue")
b2 = ax.bar([i + w / 2 for i in x], p["Off-venue"], w, color=NAVY, label="Off venue")
label(ax, b1); label(ax, b2)
ax.set_xticks(list(x)); ax.set_xticklabels(p.index, fontsize=9)
ax.legend(frameon=False, loc="upper left", fontsize=9)
finish(fig, ax, "Same product, same clearing status: venue still matters",
       "Share of new trades corrected within 30 days, on venue vs off venue",
       "3_like_for_like")
