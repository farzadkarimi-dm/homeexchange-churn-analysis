-- tests for mart_h1_member_funnel (passed 2 Dec 2026)
-- bad_1, bad_2, bad_3 = 0; rows_total = unique_member_years = 96741
SELECT
  COUNTIF(n_confirmed > n_requests) AS bad_1,
  COUNTIF(n_not_canceled > n_confirmed) AS bad_2,
  COUNTIF(n_trips_done > n_not_canceled) AS bad_3,
  COUNT(*) AS rows_total,
  COUNT(DISTINCT CONCAT(CAST(user_id AS STRING), '-', CAST(subscription_date AS STRING))) AS unique_member_years,
  SUM(n_flagged_rows) AS swaps_flagged_by_c5
FROM `wagon-bootcamp-1026.home_ex.mart_h1_member_funnel`;
