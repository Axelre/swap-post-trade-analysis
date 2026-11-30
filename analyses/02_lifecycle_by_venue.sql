-- Livscykeln per handelsplats.
-- Andelarna räknas från summorna, eftersom grupperna är olika stora.

SELECT
  venue_group,
  SUM(trades)                                               AS trades,
  ROUND(SUM(events) / SUM(trades), 3)                       AS events_per_trade,
  ROUND(100 * SUM(corrected_trades) / SUM(trades), 1)       AS pct_corrected,
  ROUND(100 * SUM(share_of_all_trades), 1)                  AS pct_of_all_trades,
  ROUND(100 * SUM(share_of_all_events), 1)                  AS pct_of_all_events
FROM {{ ref('mart_lifecycle_by_segment') }}
GROUP BY venue_group
ORDER BY events_per_trade DESC