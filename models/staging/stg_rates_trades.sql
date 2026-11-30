-- Staging-modell för DTCC:s rapporter över ränteswappar.
-- En rad per rapport. Väljer ut de kolumner analysen behöver,
-- ger dem tydliga namn och rätt datatyper. Inga beräkningar görs här.

SELECT
  -- Identitet
  dissemination_identifier                              AS report_id,
  NULLIF(original_dissemination_identifier, '')         AS original_report_id,
  SAFE_CAST(report_date AS DATE)                        AS report_date,

  -- Vad rapporten gäller
  action_type,
  NULLIF(event_type, '')                                AS event_type,
  SAFE_CAST(execution_timestamp AS TIMESTAMP)           AS executed_at,
  SAFE_CAST(event_timestamp AS TIMESTAMP)               AS event_at,

  -- Produkt
  upi_fisn                                              AS product_fisn,
  NULLIF(notional_currency_leg_1, '')                   AS notional_currency,

  -- Datum
  SAFE_CAST(effective_date AS DATE)                     AS effective_date,
  SAFE_CAST(expiration_date AS DATE)                    AS expiration_date,
  SAFE_CAST(maturity_date_of_the_underlier AS DATE)     AS underlier_maturity_date,

  -- Clearing och handelsplats
  NULLIF(cleared, '')                                   AS cleared_status,
  SAFE_CAST(mandatory_clearing_indicator AS BOOL)       AS is_mandatory_clearing,
  NULLIF(platform_identifier, '')                       AS platform_id,

  -- Övriga egenskaper
  SAFE_CAST(package_indicator AS BOOL)                  AS is_package,
  SAFE_CAST(block_trade_election_indicator AS BOOL)     AS is_block_trade,

  -- Belopp: kommatecken och plustecken tas bort.
  -- Ett plustecken betyder att beloppet är kapat i den offentliga datan.
  SAFE_CAST(
    REPLACE(REPLACE(notional_amount_leg_1, ',', ''), '+', '')
    AS FLOAT64
  )                                                     AS notional_amount,
  ENDS_WITH(notional_amount_leg_1, '+')                 AS is_notional_capped

FROM {{ source('raw', 'rates_trades') }}
