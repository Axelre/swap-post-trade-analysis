-- En rad per grupp: produkttyp x clearing x handelsplats.
-- Måtten gäller affärernas första 30 dagar.
-- Både antal (som kan summeras) och andelar (för att läsa direkt) sparas.

WITH segments AS (

  SELECT
    product_type,
    clearing_group,
    venue_group,

    -- Antal, kan summeras mellan grupper
    COUNT(*)                                  AS trades,
    SUM(events_30d)                           AS events,
    SUM(modifications_30d)                    AS modifications,
    SUM(corrections_30d)                      AS corrections,
    SUM(errors_30d)                           AS errors,
    SUM(terminations_30d)                     AS terminations,
    SUM(early_terminations_30d)               AS early_terminations,
    SUM(clearing_terminations_30d)            AS clearing_terminations,
    COUNTIF(was_corrected_30d)                AS corrected_trades,
    COUNTIF(was_modified_30d)                 AS modified_trades,
    COUNTIF(events_30d = 0)                   AS trades_without_events,

    -- Mediantid till första rättelse, bland affärer som rättades
    APPROX_QUANTILES(days_to_first_correction, 2)[OFFSET(1)] AS median_days_to_first_correction

  FROM {{ ref('mart_trade_lifecycle') }}
  GROUP BY product_type, clearing_group, venue_group

)

SELECT
  *,

  -- Andelar inom gruppen
  ROUND(SAFE_DIVIDE(events, trades), 3)              AS events_per_trade,
  ROUND(SAFE_DIVIDE(corrected_trades, trades), 4)    AS pct_trades_corrected,
  ROUND(SAFE_DIVIDE(modified_trades, trades), 4)     AS pct_trades_modified,
  ROUND(SAFE_DIVIDE(trades_without_events, trades), 4) AS pct_trades_without_events,

  -- Gruppens andel av hela marknaden
  ROUND(SAFE_DIVIDE(trades, SUM(trades) OVER ()), 4) AS share_of_all_trades,
  ROUND(SAFE_DIVIDE(events, SUM(events) OVER ()), 4) AS share_of_all_events,

  -- Små grupper ger osäkra andelar
  trades < 1000                                      AS is_small_segment

FROM segments