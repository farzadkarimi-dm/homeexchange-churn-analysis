-- 03_first_results_h4.sql
-- What:  first H4 result: renewal by acquisition channel, first subscriptions only.
-- Where: BigQuery console, project wagon-bootcamp-1026.
-- Who:   Arpi (H4), 2 Dec 2026
-- Found: full price 21,511 (renew 53.8%), referred 4,325 (55.8%), promo only 961 (60.7%),
--        referred + promo 279 (66.3%). The last two groups are small: an early but promising sign, not proof.

SELECT
  acquisition_channel,
  COUNT(*) AS members,
  ROUND(AVG(renew), 3) AS renew_rate
FROM `wagon-bootcamp-1026.home_ex.mart_h4_acquisition`
WHERE first_subscription = 1
GROUP BY acquisition_channel
ORDER BY members DESC;

SELECT
  payment_plan,
  installment_status,
  COUNT(*) AS member_years,
  ROUND(AVG(renew), 3) AS renew_rate
FROM `wagon-bootcamp-1026.home_ex.mart_h4_acquisition`
GROUP BY payment_plan, installment_status
ORDER BY member_years DESC;
