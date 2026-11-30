-- Varje kombination av produkttyp, clearing och handelsplats ska bara finnas en gång.
-- Testet går igenom om frågan inte ger några rader.

SELECT
  product_type,
  clearing_group,
  venue_group,
  COUNT(*) AS rows_per_segment
FROM {{ ref('mart_lifecycle_by_segment') }}
GROUP BY product_type, clearing_group, venue_group
HAVING COUNT(*) > 1