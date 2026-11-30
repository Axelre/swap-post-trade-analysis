-- En rad per följdhändelse (ändring, rättelse, felrapport, avslut, återupplivning)
-- som gäller en affär i int_trades.
-- Kopplingen görs via original_report_id, som pekar på affärens trade_id.
-- Händelser som gäller affärer utanför urvalet tas inte med.
-- 30-dagarsfönstret tillämpas i mart-modellen, inte här.

WITH events AS (

  SELECT *
  FROM {{ ref('stg_rates_trades') }}
  WHERE action_type IN ('MODI', 'CORR', 'EROR', 'TERM', 'REVI')
    AND original_report_id IS NOT NULL

  -- Skydd mot dubbletter: behåll en rad per rapport-id
  QUALIFY ROW_NUMBER() OVER (PARTITION BY report_id ORDER BY report_date) = 1

)

SELECT
  e.report_id                                           AS event_id,
  t.trade_id,
  e.report_date                                         AS event_report_date,
  e.event_at,

  e.action_type,
  e.event_type,
  CASE e.action_type
    WHEN 'MODI' THEN 'Modification'
    WHEN 'CORR' THEN 'Correction'
    WHEN 'EROR' THEN 'Error'
    WHEN 'TERM' THEN 'Termination'
    WHEN 'REVI' THEN 'Revival'
  END                                                   AS event_category,

  -- Antal dagar från affärens rapportdatum till händelsens
  DATE_DIFF(e.report_date, t.trade_report_date, DAY)    AS days_after_trade

FROM events AS e
INNER JOIN {{ ref('int_trades') }} AS t
  ON e.original_report_id = t.trade_id
