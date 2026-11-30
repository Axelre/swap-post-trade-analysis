-- En rad per affär i int_trades, med antalet följdhändelser
-- under affärens första 30 dagar.
-- Affärer utan händelser finns med, med 0.

WITH events_30d AS (

  SELECT
    trade_id,
    COUNT(*)                                            AS events_30d,
    COUNTIF(event_category = 'Modification')            AS modifications_30d,
    COUNTIF(event_category = 'Correction')              AS corrections_30d,
    COUNTIF(event_category = 'Error')                   AS errors_30d,
    COUNTIF(event_category = 'Termination')             AS terminations_30d,
    COUNTIF(event_category = 'Termination'
            AND event_type = 'ETRM')                    AS early_terminations_30d,
    COUNTIF(event_category = 'Termination'
            AND event_type = 'CLRG')                    AS clearing_terminations_30d,
    COUNTIF(event_category = 'Revival')                 AS revivals_30d,
    MIN(IF(event_category IN ('Correction', 'Error'),
           days_after_trade, NULL))                     AS days_to_first_correction
  FROM {{ ref('int_trade_events') }}
  -- 30-dagarsfönstret
  WHERE days_after_trade BETWEEN 0 AND 30
  GROUP BY trade_id

)

SELECT
  -- Affären
  t.trade_id,
  t.trade_report_date,
  DATE_TRUNC(t.trade_report_date, WEEK(MONDAY))         AS trade_week,
  t.product_type,
  t.currency,
  CONCAT(t.product_type, ' ', COALESCE(t.currency, 'Unknown')) AS market,
  t.clearing_group,
  t.venue_group,
  t.tenor_years,
  t.is_package,
  t.is_block_trade,

  -- Händelser under de första 30 dagarna (0 om inga)
  COALESCE(e.events_30d, 0)                             AS events_30d,
  COALESCE(e.modifications_30d, 0)                      AS modifications_30d,
  COALESCE(e.corrections_30d, 0)                        AS corrections_30d,
  COALESCE(e.errors_30d, 0)                             AS errors_30d,
  COALESCE(e.terminations_30d, 0)                       AS terminations_30d,
  COALESCE(e.early_terminations_30d, 0)                 AS early_terminations_30d,
  COALESCE(e.clearing_terminations_30d, 0)              AS clearing_terminations_30d,
  COALESCE(e.revivals_30d, 0)                           AS revivals_30d,

  -- Sant eller falskt: hände det minst en gång?
  COALESCE(e.corrections_30d, 0) + COALESCE(e.errors_30d, 0) > 0 AS was_corrected_30d,
  COALESCE(e.modifications_30d, 0) > 0                  AS was_modified_30d,

  -- Dagar till första rättelse eller felrapport (tomt om ingen)
  e.days_to_first_correction

FROM {{ ref('int_trades') }} AS t
LEFT JOIN events_30d AS e
  USING (trade_id)