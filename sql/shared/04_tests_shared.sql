-- tests for the shared tables (expected values from 1 Dec 2026)

-- row counts: 11969751 / 96741 / 23933210
SELECT 'stg_exchange' AS t, COUNT(*) AS n FROM `wagon-bootcamp-1026.home_ex.stg_exchange`
UNION ALL SELECT 'stg_subscription', COUNT(*) FROM `wagon-bootcamp-1026.home_ex.stg_subscription`
UNION ALL SELECT 'int_member_exchange', COUNT(*) FROM `wagon-bootcamp-1026.home_ex.int_member_exchange`;

-- rows per flag
-- stg_exchange: ok 11966605, canceled_not_finalized 3112, self_swap 27, end_before_start 7
SELECT quality_flag, COUNT(*) AS n FROM `wagon-bootcamp-1026.home_ex.stg_exchange` GROUP BY quality_flag;
-- stg_subscription: ok 96731, first_flag_mismatch 10
SELECT quality_flag, COUNT(*) AS n FROM `wagon-bootcamp-1026.home_ex.stg_subscription` GROUP BY quality_flag;

-- members with 2+ subscriptions in the same year: must return no rows
SELECT user_id, sub_year, COUNT(*) AS n_subs
FROM `wagon-bootcamp-1026.home_ex.stg_subscription`
GROUP BY user_id, sub_year
HAVING COUNT(*) > 1;

-- effect of dropping same-year duplicates (run on the raw table)
-- result: kept rows renew 0.666, dropped rows renew 0.581
SELECT
  is_multi,
  COUNT(*) AS n_rows,
  ROUND(AVG(renew), 3) AS renew_rate
FROM (
  SELECT
    renew,
    COUNT(*) OVER (PARTITION BY user_id, EXTRACT(YEAR FROM subscription_date)) > 1 AS is_multi
  FROM `wagon-bootcamp-1026.home_ex.subscription`
)
GROUP BY is_multi;
