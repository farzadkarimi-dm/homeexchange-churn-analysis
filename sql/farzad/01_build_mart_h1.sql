-- mart_h1_member_funnel: one row per member-year, furthest funnel step reached
-- question: where do members drop off between request and renewal?
-- input:  stg_subscription, int_member_exchange

CREATE OR REPLACE TABLE `wagon-bootcamp-1026.home_ex.mart_h1_member_funnel` AS
WITH
-- c6: member-years we can judge
subs AS (
  SELECT user_id, subscription_date, window_end, sub_year, renew,
         first_subscription, tenure_years, country
  FROM `wagon-bootcamp-1026.home_ex.stg_subscription`
  WHERE quality_flag IN ('ok', 'first_flag_mismatch')
),

-- c6: only the member's activity inside their subscription year
joined AS (
  SELECT
    s.*,
    e.conversation_id, e.is_creator, e.finalized_date, e.canceled_date, e.end_date
  FROM subs AS s
  LEFT JOIN `wagon-bootcamp-1026.home_ex.int_member_exchange` AS e
    ON e.user_id = s.user_id
   AND e.created_date >= IF(s.first_subscription = 1,
                            DATE_SUB(s.subscription_date, INTERVAL 30 DAY),
                            s.subscription_date)
   AND e.created_date < s.window_end
),

-- c5: do the dates of each swap make sense for this member-year?
coherence AS (
  SELECT
    *,
    CASE
      WHEN conversation_id IS NULL THEN 'no_activity'
      WHEN finalized_date >= window_end THEN 'confirmed_after_year'
      WHEN end_date < finalized_date THEN 'trip_before_confirmed'
      WHEN canceled_date > end_date THEN 'canceled_after_trip'
      ELSE 'ok'
    END AS h1_flag
  FROM joined
),

-- funnel counts per member-year; flagged swaps count as requests only
funnel AS (
  SELECT
    user_id, subscription_date, sub_year, renew, first_subscription, tenure_years, country,
    COUNT(DISTINCT conversation_id) AS n_requests,
    COUNT(DISTINCT IF(is_creator, conversation_id, NULL)) AS n_requests_sent,
    COUNT(DISTINCT IF(NOT is_creator, conversation_id, NULL)) AS n_requests_received,
    COUNT(DISTINCT IF(h1_flag = 'ok' AND finalized_date IS NOT NULL,
                      conversation_id, NULL)) AS n_confirmed,
    COUNT(DISTINCT IF(h1_flag = 'ok' AND finalized_date IS NOT NULL AND canceled_date IS NULL,
                      conversation_id, NULL)) AS n_not_canceled,
    COUNT(DISTINCT IF(h1_flag = 'ok' AND finalized_date IS NOT NULL AND canceled_date IS NULL
                      AND end_date < window_end, conversation_id, NULL)) AS n_trips_done,
    COUNTIF(h1_flag NOT IN ('ok', 'no_activity')) AS n_flagged_rows
  FROM coherence
  GROUP BY user_id, subscription_date, sub_year, renew, first_subscription, tenure_years, country
)

SELECT
  *,
  CASE
    WHEN n_trips_done > 0 THEN '4_trip_done'
    WHEN n_not_canceled > 0 THEN '3_confirmed_trip_later'
    WHEN n_confirmed > 0 THEN '2_confirmed_then_canceled'
    WHEN n_requests > 0 THEN '1_requests_only'
    ELSE '0_no_activity'
  END AS funnel_stage
FROM funnel;
