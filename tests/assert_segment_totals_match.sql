-- Summan av affärer i alla grupper ska vara lika med antalet affärer i int_trades.
-- Testet går igenom om frågan inte ger några rader.

WITH segment_total AS (
  SELECT SUM(trades) AS trades
  FROM {{ ref('mart_lifecycle_by_segment') }}
),

trade_total AS (
  SELECT COUNT(*) AS trades
  FROM {{ ref('int_trades') }}
)

SELECT
  s.trades AS trades_in_segments,
  t.trades AS trades_in_int_trades
FROM segment_total AS s
CROSS JOIN trade_total AS t
WHERE s.trades != t.trades