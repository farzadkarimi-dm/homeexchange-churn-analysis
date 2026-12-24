-- 01_build_mart_h2.sql
-- What:  H2 "aha moment" mart: one row per FIRST subscription (27,076 rows).
--        Does a swap in year one make new members renew? How many swaps, and how soon?
-- Where: BigQuery console, project wagon-bootcamp-1026. Needs stg_subscription and int_member_exchange.
-- Who:   Helen (H2), built 2 Dec 2026. This is the final version that built the table.
-- C6 (contextual relevance): first subscriptions only; requests from 30 days before paying until the year ends.
-- C5 (coherence): a swap counts only if confirmed inside year one, and all three counts use that same rule.

CREATE OR REPLACE TABLE `wagon-bootcamp-1026.home_ex.mart_h2_first_year` AS
WITH
-- C6: first subscriptions only
first_year AS (
  SELECT user_id, subscription_date, window_end, sub_year, renew, country
  FROM `wagon-bootcamp-1026.home_ex.stg_subscription`
  WHERE first_subscription = 1
    AND quality_flag IN ('ok', 'first_flag_mismatch')  -- keep the 10 mismatch rows
),
-- C6 + C5: year-one activity; a swap counts only if confirmed inside the year
activity AS (
  SELECT
    f.user_id, f.subscription_date, f.sub_year, f.renew, f.country,
    MIN(IF(e.finalized_date < f.window_end, e.finalized_date, NULL)) AS first_confirmed_date,
    COUNT(DISTINCT IF(e.finalized_date < f.window_end, e.conversation_id, NULL)) AS n_confirmed_y1,
    COUNT(DISTINCT IF(e.finalized_date < f.window_end AND e.canceled_date IS NULL
                      AND e.end_date < f.window_end, e.conversation_id, NULL)) AS n_trips_done_y1
  FROM first_year AS f
  LEFT JOIN `wagon-bootcamp-1026.home_ex.int_member_exchange` AS e
    ON e.user_id = f.user_id
   AND e.created_date >= DATE_SUB(f.subscription_date, INTERVAL 30 DAY)
   AND e.created_date < f.window_end
  GROUP BY f.user_id, f.subscription_date, f.sub_year, f.renew, f.country
)
SELECT
  *,
  DATE_DIFF(first_confirmed_date, subscription_date, DAY) AS days_to_first_swap,
  CASE
    WHEN n_confirmed_y1 = 0 THEN '0'
    WHEN n_confirmed_y1 = 1 THEN '1'
    WHEN n_confirmed_y1 = 2 THEN '2'
    ELSE '3+'
  END AS swap_count_bucket,
  CASE
    WHEN first_confirmed_date IS NULL THEN 'no swap'
    WHEN DATE_DIFF(first_confirmed_date, subscription_date, DAY) < 0 THEN 'before signup'
    WHEN DATE_DIFF(first_confirmed_date, subscription_date, DAY) <= 30 THEN '0-30 days'
    WHEN DATE_DIFF(first_confirmed_date, subscription_date, DAY) <= 90 THEN '31-90 days'
    WHEN DATE_DIFF(first_confirmed_date, subscription_date, DAY) <= 180 THEN '91-180 days'
    ELSE '181-365 days'
  END AS timing_bucket
FROM activity;
