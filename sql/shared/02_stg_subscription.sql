-- stg_subscription: one row per member-year, cleaned
-- input:  home_ex.subscription (raw)
-- output: home_ex.stg_subscription

CREATE OR REPLACE TABLE `wagon-bootcamp-1026.home_ex.stg_subscription` AS
WITH
-- c1 completeness
completeness AS (
  SELECT
    * EXCEPT (country, region, department, city),
    COALESCE(country, 'Unknown') AS country,
    COALESCE(region, 'Unknown') AS region,
    COALESCE(department, 'Unknown') AS department,
    COALESCE(city, 'Unknown') AS city
  FROM `wagon-bootcamp-1026.home_ex.subscription`
  WHERE user_id IS NOT NULL
    AND subscription_date IS NOT NULL
    AND renew IS NOT NULL
),

-- c2 consistency: same country format as stg_exchange, flags never NULL
consistency AS (
  SELECT
    * REPLACE (
      UPPER(TRIM(country)) AS country,
      IFNULL(referral, 0) AS referral,
      IFNULL(promotion, 0) AS promotion,
      IFNULL(payment3x, 0) AS payment3x,
      IFNULL(payment2, 0) AS payment2,
      IFNULL(payment3, 0) AS payment3
    )
  FROM completeness
),

-- c3 correctness: only possible values
correctness AS (
  SELECT *
  FROM consistency
  WHERE renew IN (0, 1)
    AND subscription_date BETWEEN DATE '2019-01-01' AND DATE '2021-12-31'
),

-- c4a conformity: one row per member per subscription date
dedup AS (
  SELECT * EXCEPT (row_nb)
  FROM (
    SELECT *, ROW_NUMBER() OVER (PARTITION BY user_id, subscription_date ORDER BY renew DESC) AS row_nb
    FROM correctness
  )
  WHERE row_nb = 1
),

-- c4b conformity: one subscription per member per year; members breaking the rule are dropped
conformity AS (
  SELECT * EXCEPT (subs_in_year)
  FROM (
    SELECT *, COUNT(*) OVER (PARTITION BY user_id, EXTRACT(YEAR FROM subscription_date)) AS subs_in_year
    FROM dedup
  )
  WHERE subs_in_year = 1
)

-- helper columns + shared flag
SELECT
  *,
  EXTRACT(YEAR FROM subscription_date) AS sub_year,
  DATE_ADD(subscription_date, INTERVAL 1 YEAR) AS window_end,
  DATE_DIFF(subscription_date, first_subscription_date, YEAR) AS tenure_years,
  CASE
    WHEN first_subscription_date IS NULL THEN 'missing_first_date'
    WHEN subscription_date < first_subscription_date THEN 'before_first_sub'
    WHEN first_subscription = 1 AND subscription_date != first_subscription_date THEN 'first_flag_mismatch'
    WHEN first_subscription = 0 AND subscription_date = first_subscription_date THEN 'first_flag_mismatch'
    WHEN payment3x = 0 AND (payment2 = 1 OR payment3 = 1) THEN 'instalment_without_3x'
    ELSE 'ok'
  END AS quality_flag
FROM conformity;
