-- De grupper som får flest följdhändelser per affär,
-- bland grupper med minst 1 000 affärer.
-- Jämför gruppens andel av affärerna med dess andel av händelserna.

SELECT
  product_type,
  clearing_group,
  venue_group,
  trades,
  events_per_trade,
  ROUND(100 * pct_trades_corrected, 1)                      AS pct_corrected,
  ROUND(100 * share_of_all_trades, 1)                       AS pct_of_all_trades,
  ROUND(100 * share_of_all_events, 1)                       AS pct_of_all_events
FROM {{ ref('mart_lifecycle_by_segment') }}
WHERE NOT is_small_segment
ORDER BY events_per_trade DESC
