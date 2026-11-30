-- Livscykeln för alla följda affärer: händelser per affär,
-- andel rättade och ändrade, och andel utan följdhändelser.

SELECT
  COUNT(*)                                                  AS trades,
  ROUND(AVG(events_30d), 3)                                 AS events_per_trade,
  ROUND(100 * AVG(CAST(was_corrected_30d AS INT64)), 1)     AS pct_corrected,
  ROUND(100 * AVG(CAST(was_modified_30d AS INT64)), 1)      AS pct_modified,
  ROUND(100 * COUNTIF(events_30d = 0) / COUNT(*), 1)        AS pct_without_events
FROM {{ ref('mart_trade_lifecycle') }}