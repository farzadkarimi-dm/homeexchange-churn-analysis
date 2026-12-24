-- 01_build_mart_h4.sql
-- What:  H4 acquisition mart: one row per member-year (96,741 rows).
--        Do referred members renew more than promo or full-price members? Does paying in 3 instalments matter?
-- Where: BigQuery console, project wagon-bootcamp-1026. Needs stg_subscription only.
-- Who:   Arpi (H4), built 2 Dec 2026. This is the final version that built the table
--        Her first draft, "Data Cleaning" in this folder, is kept as she pushed it on 3 Dec
--        (it uses the old clean_ table names, so it won't run today).
-- C6 (contextual relevance): channels are compared on first subscriptions only; promo_type keeps
--        promos at joining (acquisition) apart from promos at renewal (retention).
-- C5 (coherence): each referral/promo combination maps to exactly one channel; one payment plan per row.

CREATE OR REPLACE TABLE `wagon-bootcamp-1026.home_ex.mart_h4_acquisition` AS
SELECT
  user_id, subscription_date, sub_year, country,
  renew, first_subscription, referral, promotion,
  CASE
    WHEN referral = 1 AND promotion = 1 THEN 'referred + promo'
    WHEN referral = 1 THEN 'referred'
    WHEN promotion = 1 THEN 'promo only'
    ELSE 'full price'
  END AS acquisition_channel,
  CASE
    WHEN promotion = 0 THEN 'no promo'
    WHEN first_subscription = 1 THEN 'promo to join'
    ELSE 'promo to renew'
  END AS promo_type,
  IF(payment3x = 1, '3 installments', 'single payment') AS payment_plan,
  CASE
    WHEN payment3x = 0 THEN 'not applicable'
    WHEN payment2 = 1 AND payment3 = 1 THEN 'all installments paid'
    ELSE 'missed installment'
  END AS installment_status
FROM `wagon-bootcamp-1026.home_ex.stg_subscription`
WHERE quality_flag IN ('ok', 'first_flag_mismatch');  -- keep the 10 mismatch rows
