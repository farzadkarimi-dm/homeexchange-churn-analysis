-- 03_first_results_h3.sql
-- What:  first H3 result: renewal by member role, all member-years, then split by tenure.
-- Where: BigQuery console, project wagon-bootcamp-1026.
-- Who:   Joshua (H3), 2 Dec 2026
-- Found: no swap 39,411 (renew 57.3%), host and guest 23,677 (79.0%), guest only 17,745 (63.5%),
--        host only 8,187 (74.2%), reciprocal only 7,721 (75.8%).
--        Split by tenure before concluding: loyal members host more and renew more anyway.

SELECT
  member_role,
  COUNT(*) AS member_years,
  ROUND(AVG(renew), 3) AS renew_rate
FROM `wagon-bootcamp-1026.home_ex.mart_h3_member_types`
GROUP BY member_role
ORDER BY member_years DESC;

SELECT
  tenure_bucket,
  member_role,
  COUNT(*) AS member_years,
  ROUND(AVG(renew), 3) AS renew_rate
FROM `wagon-bootcamp-1026.home_ex.mart_h3_member_types`
GROUP BY tenure_bucket, member_role
ORDER BY tenure_bucket, member_role;
