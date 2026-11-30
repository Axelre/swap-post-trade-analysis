-- Ingen följdhändelse får rapporteras före sin affär.
-- Testet går igenom om frågan inte ger några rader.

SELECT
  event_id,
  trade_id,
  days_after_trade
FROM {{ ref('int_trade_events') }}
WHERE days_after_trade < 0