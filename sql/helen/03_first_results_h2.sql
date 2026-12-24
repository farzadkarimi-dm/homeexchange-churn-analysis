-- 03_first_results_h2.sql
-- What:  first H2 result: renewal of new members by how soon (and whether) they got their first swap.
-- Where: BigQuery console, project wagon-bootcamp-1026.
-- Who:   Helen (H2), 2 Dec 2026
-- Found: 5,385 new members (20%) had no swap in year one and renewed 39.9%; with a swap, 57-64%.

SELECT
  timing_bucket,
  COUNT(*) AS members,
  ROUND(AVG(renew), 3) AS renew_rate
FROM `wagon-bootcamp-1026.home_ex.mart_h2_first_year`
GROUP BY timing_bucket
ORDER BY timing_bucket;

SELECT
  swap_count_bucket,
  COUNT(*) AS members,
  ROUND(AVG(renew), 3) AS renew_rate
FROM `wagon-bootcamp-1026.home_ex.mart_h2_first_year`
GROUP BY swap_count_bucket
ORDER BY swap_count_bucket;
