-- 02_tests_h4.sql
-- What:  checks mart_h4_acquisition against stg_subscription, and the label logic.
-- Where: BigQuery console, project wagon-bootcamp-1026. Run after 01_build_mart_h4.sql.
-- Who:   Arpi (H4). Passed on 2 Dec 2026 (expected values in the comments).


-- Test 1: source check. Every copied value must match stg_subscription.
WITH t AS (
  SELECT * FROM `wagon-bootcamp-1026.home_ex.mart_h4_acquisition`
),
s AS (
  SELECT user_id, subscription_date, renew, first_subscription,
         referral, promotion, payment3x
  FROM `wagon-bootcamp-1026.home_ex.stg_subscription`
)
SELECT
  COUNT(*) AS rows_total,                                                         -- 96741
  COUNT(DISTINCT CONCAT(CAST(t.user_id AS STRING), '-', CAST(t.subscription_date AS STRING)))
    AS unique_member_years,                                                       -- 96741
  COUNTIF(s.user_id IS NULL) AS not_in_source,                                    -- 0
  COUNTIF(t.renew != s.renew) AS renew_changed,                                   -- 0
  COUNTIF(t.first_subscription != s.first_subscription) AS first_sub_changed,     -- 0
  COUNTIF(t.referral != s.referral OR t.promotion != s.promotion) AS flags_changed,  -- 0
  COUNTIF((LOWER(t.payment_plan) = 'single payment') != (s.payment3x = 0)) AS plan_mismatch  -- 0
FROM t
LEFT JOIN s USING (user_id, subscription_date);


-- Test 2: channel logic. Each referral/promo combination must have exactly one label.
SELECT referral, promotion, acquisition_channel, COUNT(*) AS n
FROM `wagon-bootcamp-1026.home_ex.mart_h4_acquisition`
GROUP BY referral, promotion, acquisition_channel
ORDER BY referral, promotion;


-- Test 3: instalment logic.
SELECT
  s.payment3x, s.payment2, s.payment3,
  t.payment_plan,
  t.installment_status,
  COUNT(*) AS n
FROM `wagon-bootcamp-1026.home_ex.mart_h4_acquisition` AS t
JOIN `wagon-bootcamp-1026.home_ex.stg_subscription` AS s USING (user_id, subscription_date)
GROUP BY 1, 2, 3, 4, 5
ORDER BY 1, 2, 3;


-- Test 4: promos at joining vs at renewal (promo_type must keep them apart)
SELECT
  COUNTIF(first_subscription = 0 AND promotion = 1) AS promos_at_renewal,   -- 998
  COUNTIF(first_subscription = 1 AND promotion = 1) AS promos_at_joining    -- 1240
FROM `wagon-bootcamp-1026.home_ex.mart_h4_acquisition`;
