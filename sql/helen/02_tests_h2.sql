-- 02_tests_h2.sql
-- What:  checks mart_h2_first_year: right size, one row per new member, counts and buckets that make sense.
-- Where: BigQuery console, project wagon-bootcamp-1026. Run after 01_build_mart_h2.sql.
-- Who:   Helen (H2). Passed on 2 Dec 2026 (expected values in the comments).

WITH t AS (
  SELECT * FROM `wagon-bootcamp-1026.home_ex.mart_h2_first_year`
),
src AS (
  SELECT COUNT(*) AS n_first_subs
  FROM `wagon-bootcamp-1026.home_ex.stg_subscription`
  WHERE first_subscription = 1
    AND quality_flag IN ('ok', 'first_flag_mismatch')
)
SELECT
  (SELECT COUNT(*) FROM t) AS rows_total,                                              -- 27076
  (SELECT n_first_subs FROM src) AS n_first_subs,                                      -- 27076
  (SELECT COUNT(DISTINCT CONCAT(CAST(user_id AS STRING), '-', CAST(subscription_date AS STRING))) FROM t)
    AS unique_member_years,                                                            -- 27076
  (SELECT COUNTIF(renew IS NULL) FROM t) AS missing_renew,                             -- 0
  (SELECT COUNTIF(n_trips_done_y1 > n_confirmed_y1) FROM t) AS bad_trips,              -- 0
  (SELECT COUNTIF((first_confirmed_date IS NULL) != (n_confirmed_y1 = 0)) FROM t) AS bad_null_logic,  -- 0
  (SELECT COUNTIF(days_to_first_swap < -30) FROM t) AS too_early,                      -- 0
  (SELECT COUNTIF(days_to_first_swap > 365) FROM t) AS after_year,                     -- 0
  (SELECT COUNTIF(LOWER(timing_bucket) = 'no swap' AND first_confirmed_date IS NOT NULL) FROM t) AS bad_bucket;  -- 0
