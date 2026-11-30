-- Vilka sorters följdhändelser det är, per handelsplats och clearing.
-- Varje andel är en del av gruppens alla händelser.

SELECT
  venue_group,
  clearing_group,
  SUM(trades)                                                         AS trades,
  SUM(events)                                                         AS events,
  ROUND(100 * SUM(corrections + errors) / SUM(events), 1)             AS pct_corrections,
  ROUND(100 * SUM(modifications) / SUM(events), 1)                    AS pct_modifications,
  ROUND(100 * SUM(early_terminations) / SUM(events), 1)               AS pct_early_terminations,
  ROUND(100 * SUM(clearing_terminations) / SUM(events), 1)            AS pct_clearing_terminations,
  ROUND(100 * SUM(terminations - early_terminations
                  - clearing_terminations) / SUM(events), 1)          AS pct_other_terminations
FROM {{ ref('mart_lifecycle_by_segment') }}
GROUP BY venue_group, clearing_group
ORDER BY events DESC