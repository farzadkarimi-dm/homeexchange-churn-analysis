-- 07_tests_mart_member_year.sql
-- What:  checks that mart_member_year is complete and matches the four marts.
-- Where: BigQuery console, project wagon-bootcamp-1026. Run after 06_build_mart_member_year.sql.
-- Who:   Farzad (team lead). All three tests passed on 7 Dec 2026 (expected values in the comments).


-- Test A: is the table complete?
SELECT
  COUNT(*) AS rows_total,                                                        -- 96741
  COUNT(DISTINCT CONCAT(CAST(user_id AS STRING), '-', CAST(subscription_date AS STRING)))
    AS unique_member_years,                                                      -- 96741
  COUNTIF(first_subscription = 1 AND timing_bucket IS NULL) AS new_missing_h2,   -- 0
  COUNTIF(first_subscription = 0 AND timing_bucket IS NOT NULL) AS returning_with_h2,  -- 0
  COUNTIF(member_role IS NULL) AS missing_h3,                                    -- 0
  COUNTIF(acquisition_channel IS NULL) AS missing_h4,                            -- 0
  COUNTIF(stage_label IS NULL) AS missing_label,                                 -- 0
  ROUND(AVG(renew), 3) AS renew_rate                                             -- 0.667
FROM `wagon-bootcamp-1026.home_ex.mart_member_year`;


-- Test B: does the new-member funnel match the H1 notebook?
SELECT
  COUNT(*) AS paid,                          -- 27076
  SUM(reached_request) AS request,           -- 26661
  SUM(reached_confirmed) AS confirmed,       -- 21680
  SUM(kept_swap) AS kept,                    -- 19765
  SUM(reached_trip_done) AS trip_done        -- 19263
FROM `wagon-bootcamp-1026.home_ex.mart_member_year`
WHERE first_subscription = 1;


-- Test C: do the four marts agree? (all 0)
SELECT
  COUNTIF(h2.user_id IS NOT NULL AND h1.renew != h2.renew) AS renew_h1_vs_h2,     -- 0
  COUNTIF(h1.renew != h3.renew) AS renew_h1_vs_h3,                                -- 0
  COUNTIF(h1.renew != h4.renew) AS renew_h1_vs_h4,                                -- 0
  COUNTIF(h1.first_subscription != h3.first_subscription
       OR h1.first_subscription != h4.first_subscription) AS first_sub_mismatch   -- 0
FROM `wagon-bootcamp-1026.home_ex.mart_h1_member_funnel` AS h1
LEFT JOIN `wagon-bootcamp-1026.home_ex.mart_h2_first_year` AS h2
  ON h2.user_id = h1.user_id AND h2.subscription_date = h1.subscription_date
LEFT JOIN `wagon-bootcamp-1026.home_ex.mart_h3_member_types` AS h3
  ON h3.user_id = h1.user_id AND h3.subscription_date = h1.subscription_date
LEFT JOIN `wagon-bootcamp-1026.home_ex.mart_h4_acquisition` AS h4
  ON h4.user_id = h1.user_id AND h4.subscription_date = h1.subscription_date;
