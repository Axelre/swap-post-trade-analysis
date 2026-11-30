-- Skillnaden mellan på och utanför handelsplats,
-- inom samma produkttyp och samma clearing.

SELECT
  product_type,
  clearing_group,
  venue_group,
  trades,
  events_per_trade,
  ROUND(100 * pct_trades_corrected, 1)                      AS pct_corrected,
  is_small_segment
FROM {{ ref('mart_lifecycle_by_segment') }}
WHERE product_type IN ('OIS', 'Fixed-Float')
  AND venue_group != 'Unknown'
ORDER BY product_type, clearing_group, venue_group
