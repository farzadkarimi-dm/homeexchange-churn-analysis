-- 00_exploration.sql
-- What:  first look at the two raw tables, before any cleaning (30 Nov 2026).
--        These results decided the 6C cleaning steps in 01-03.
-- Where: BigQuery console, project wagon-bootcamp-1026. Each query reads only a few columns (3-530 MB).
-- Who:   Farzad (team lead)
-- Note:  never SELECT * on the raw exchange table (1.8 GB).


-- Q1: size and dates of exchange
-- Found: 11,969,751 rows, 10,901,302 conversations; stay dates from year 0002 to 2566
SELECT
  COUNT(*) AS n_rows,
  COUNT(DISTINCT conversation_id) AS n_conversations,
  COUNT(DISTINCT exchange_id) AS n_exchanges,
  MIN(created_at) AS first_request,
  MAX(created_at) AS last_request,
  MIN(start_on) AS first_stay,
  MAX(start_on) AS last_stay
FROM `wagon-bootcamp-1026.home_ex.exchange`;


-- Q2: funnel steps (H1 core)
-- Found: only about 3% of requests become a confirmed swap
SELECT
  exchange_type,
  COUNT(DISTINCT conversation_id) AS requests,
  COUNT(DISTINCT IF(finalized_at IS NOT NULL, conversation_id, NULL)) AS finalized,
  COUNT(DISTINCT IF(canceled_at IS NOT NULL, conversation_id, NULL)) AS canceled,
  COUNT(DISTINCT IF(finalized_at IS NOT NULL AND canceled_at IS NULL
        AND end_on < CURRENT_DATE(), conversation_id, NULL)) AS trip_done
FROM `wagon-bootcamp-1026.home_ex.exchange`
GROUP BY exchange_type;


-- Q3: how many rows per conversation?
-- Found: a reciprocal swap is 2 rows, so we always count DISTINCT conversation_id
SELECT rows_per_conversation, COUNT(*) AS n_conversations
FROM (
  SELECT conversation_id, COUNT(*) AS rows_per_conversation
  FROM `wagon-bootcamp-1026.home_ex.exchange`
  GROUP BY conversation_id
)
GROUP BY rows_per_conversation
ORDER BY rows_per_conversation;


-- Q4: dirty data check
-- Found: 3,112 cancelled but never confirmed; 7 stays ending before they start; no duplicate exchanges
SELECT
  COUNTIF(DATE(finalized_at) < DATE(created_at)) AS finalized_before_request,
  COUNTIF(canceled_at IS NOT NULL AND finalized_at IS NULL) AS canceled_not_finalized,
  COUNTIF(DATE(canceled_at) < DATE(finalized_at)) AS canceled_before_finalized,
  COUNTIF(end_on < start_on) AS end_before_start,
  COUNTIF(guest_user_id IS NULL OR host_user_id IS NULL) AS missing_user,
  COUNT(*) - COUNT(DISTINCT exchange_id) AS duplicate_exchange_rows
FROM `wagon-bootcamp-1026.home_ex.exchange`;


-- Q5: subscription basics and renewal by year
-- Found: subscriptions cover 2019-2021 only; renewal 59% (2019) -> 67% (2020) -> 73% (2021)
SELECT
  EXTRACT(YEAR FROM subscription_date) AS sub_year,
  COUNT(*) AS n_subs,
  COUNT(DISTINCT user_id) AS n_users,
  ROUND(AVG(renew), 3) AS renew_rate,
  ROUND(AVG(first_subscription), 3) AS share_first_sub
FROM `wagon-bootcamp-1026.home_ex.subscription`
GROUP BY sub_year
ORDER BY sub_year;


-- Q6: exchanges per year (compare with Q5: do the two tables cover the same years?)
-- Found: exchanges run to Nov 2022, so renewals of 2021 subscriptions are covered
SELECT
  EXTRACT(YEAR FROM created_at) AS req_year,
  COUNT(DISTINCT conversation_id) AS requests,
  COUNT(DISTINCT IF(finalized_at IS NOT NULL, conversation_id, NULL)) AS finalized
FROM `wagon-bootcamp-1026.home_ex.exchange`
GROUP BY req_year
ORDER BY req_year;
