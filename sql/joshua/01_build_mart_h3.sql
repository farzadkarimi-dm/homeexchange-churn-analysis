-- 01_build_mart_h3.sql
-- What:  H3 "who stays" mart: one row per member-year (96,741 rows).
--        Do hosts renew more than guest-only members? Do loyal members renew more than first-year ones?
-- Where: BigQuery console, project wagon-bootcamp-1026. Needs stg_subscription and int_member_exchange.
-- Who:   Joshua (H3), built 2 Dec 2026. This is the final version that built the table.
-- C6 (contextual relevance): only real swaps count: confirmed inside the member-year and not cancelled.
-- C5 (coherence): tenure_bucket 'year 1' should match first_subscription = 1 (107 accepted source exceptions).

CREATE OR REPLACE TABLE `wagon-bootcamp-1026.home_ex.mart_h3_member_types` AS
WITH
subs AS (
  SELECT user_id, subscription_date, window_end, sub_year, renew,
         first_subscription, tenure_years, country
  FROM `wagon-bootcamp-1026.home_ex.stg_subscription`
  WHERE quality_flag IN ('ok', 'first_flag_mismatch')  -- keep the 10 mismatch rows
),
-- C6: only real swaps inside the member-year
swaps AS (
  SELECT
    s.user_id, s.subscription_date, s.sub_year, s.renew,
    s.first_subscription, s.tenure_years, s.country,
    COUNT(DISTINCT IF(e.role = 'host' AND e.exchange_type = 'NON_RECIPROCAL', e.conversation_id, NULL)) AS n_hosted,
    COUNT(DISTINCT IF(e.role = 'guest' AND e.exchange_type = 'NON_RECIPROCAL', e.conversation_id, NULL)) AS n_guested,
    COUNT(DISTINCT IF(e.exchange_type = 'RECIPROCAL', e.conversation_id, NULL)) AS n_reciprocal,
    MAX(IF(e.role = 'host', e.home_type, NULL)) AS own_home_type,
    MAX(IF(e.role = 'host', e.residence_type, NULL)) AS own_residence_type
  FROM subs AS s
  LEFT JOIN `wagon-bootcamp-1026.home_ex.int_member_exchange` AS e
    ON e.user_id = s.user_id
   AND e.finalized_date < s.window_end
   AND e.canceled_date IS NULL
   AND e.created_date >= IF(s.first_subscription = 1,
                            DATE_SUB(s.subscription_date, INTERVAL 30 DAY),
                            s.subscription_date)
   AND e.created_date < s.window_end
  GROUP BY s.user_id, s.subscription_date, s.sub_year, s.renew,
           s.first_subscription, s.tenure_years, s.country
)
SELECT
  *,
  CASE
    WHEN n_hosted + n_guested + n_reciprocal = 0 THEN 'no swap'
    WHEN n_hosted + n_guested = 0 THEN 'reciprocal only'
    WHEN n_guested = 0 THEN 'host only'
    WHEN n_hosted = 0 THEN 'guest only'
    ELSE 'host and guest'
  END AS member_role,
  CASE
    WHEN tenure_years IS NULL THEN 'unknown'
    WHEN tenure_years <= 0 THEN 'year 1'
    WHEN tenure_years = 1 THEN 'year 2'
    ELSE 'year 3+'
  END AS tenure_bucket
FROM swaps;
