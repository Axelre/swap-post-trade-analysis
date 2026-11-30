-- En rad per ny affär som följs i livscykelanalysen.
-- Urval: nya affärer (NEWT + TRAD) rapporterade 31 juli - 30 september 2026,
-- så att varje affär kan följas i 30 dagar inom dataperioden.
-- Lägger till produkttyp, clearing- och handelsplatsgrupp samt löptid.

WITH new_trades AS (

  SELECT *
  FROM {{ ref('stg_rates_trades') }}
  WHERE action_type = 'NEWT'
    AND event_type = 'TRAD'
    AND report_date BETWEEN '2026-07-31' AND '2026-09-30'

  -- Skydd mot dubbletter: behåll en rad per rapport-id
  QUALIFY ROW_NUMBER() OVER (PARTITION BY report_id ORDER BY report_date) = 1

)

SELECT
  report_id                                   AS trade_id,
  report_date                                 AS trade_report_date,
  executed_at,

  -- Produkt
  product_fisn,
  CASE
    WHEN product_fisn LIKE '%Swap OIS%'     THEN 'OIS'
    WHEN product_fisn LIKE '%Swap Fxd Flt%' THEN 'Fixed-Float'
    WHEN product_fisn LIKE '%Swap Infl%'    THEN 'Inflation'
    WHEN product_fisn LIKE '%Swap Flt Flt%' THEN 'Basis'
    WHEN product_fisn LIKE 'NA/O %'         THEN 'Swaption'
    WHEN product_fisn LIKE '%Fwd%'          THEN 'FRA'
    ELSE 'Other'
  END                                         AS product_type,
  notional_currency                           AS currency,

  -- Clearing: I (ska cleras) och Y (clearad) räknas som clearade
  CASE
    WHEN cleared_status IN ('I', 'Y') THEN 'Cleared'
    WHEN cleared_status = 'N'         THEN 'Uncleared'
    ELSE 'Unknown'
  END                                         AS clearing_group,

  -- Handelsplats: BILT och XOFF är utanför handelsplats.
  -- Saknat värde och XXXX räknas som okänt.
  CASE
    WHEN platform_id IN ('BILT', 'XOFF')             THEN 'Off-venue'
    WHEN platform_id IS NULL OR platform_id = 'XXXX' THEN 'Unknown'
    ELSE 'On-venue'
  END                                         AS venue_group,

  -- Löptid i år. För swapoptioner är det optionens löptid.
  ROUND(DATE_DIFF(expiration_date, effective_date, DAY) / 365.25, 2) AS tenor_years,

  is_package,
  is_block_trade

FROM new_trades
