-- 02_tests_h3.sql
-- What:  recounts the real swaps from scratch and compares them row by row with mart_h3_member_types.
-- Where: BigQuery console, project wagon-bootcamp-1026. Run after 01_build_mart_h3.sql.
-- Who:   Joshua (H3). Passed on 2 Dec 2026 (expected values in the comments).

WITH t AS (
  SELECT * FROM `wagon-bootcamp-1026.home_ex.mart_h3_member_types`
),
s AS (
  SELECT user_id, subscription_date, first_subscription, window_end
  FROM `wagon-bootcamp-1026.home_ex.stg_subscription`
),
expected AS (
  SELECT
    s.user_id, s.subscription_date,
    COUNT(DISTINCT e.conversation_id) AS expected_swaps
  FROM s
  LEFT JOIN `wagon-bootcamp-1026.home_ex.int_member_exchange` AS e
    ON e.user_id = s.user_id
   AND e.finalized_date < s.window_end
   AND e.canceled_date IS NULL
   AND e.created_date >= IF(s.first_subscription = 1,
                            DATE_SUB(s.subscription_date, INTERVAL 30 DAY),
                            s.subscription_date)
   AND e.created_date < s.window_end
  GROUP BY s.user_id, s.subscription_date
)
SELECT
  COUNT(*) AS rows_total,                                                         -- 96741
  COUNT(DISTINCT CONCAT(CAST(t.user_id AS STRING), '-', CAST(t.subscription_date AS STRING)))
    AS unique_member_years,                                                       -- 96741
  COUNTIF(t.n_hosted + t.n_guested + t.n_reciprocal != x.expected_swaps)
    AS wrong_swap_count,                                                          -- 0
  MAX(t.n_hosted + t.n_guested + t.n_reciprocal) AS max_swaps_in_table,           -- 59
  MAX(x.expected_swaps) AS max_swaps_expected,                                    -- 59
  COUNTIF((t.member_role = 'no swap') != (t.n_hosted + t.n_guested + t.n_reciprocal = 0))
    AS bad_role,                                                                  -- 0
  COUNTIF((t.tenure_bucket = 'year 1') != (s.first_subscription = 1))
    AS tenure_mismatch,                                                           -- 107 (accepted)
  COUNTIF(t.n_hosted + t.n_reciprocal > 0 AND t.own_residence_type IS NULL)
    AS host_without_home                                                          -- 186 (accepted)
FROM t
JOIN expected AS x USING (user_id, subscription_date)
JOIN s USING (user_id, subscription_date);
