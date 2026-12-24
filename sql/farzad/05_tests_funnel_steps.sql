-- 05_tests_funnel_steps.sql
-- What:  checks that the funnel table gives the same new-member funnel as the H1 notebook.
-- Where: BigQuery console, project wagon-bootcamp-1026. Run after 04_build_funnel_steps.sql.
-- Who:   Farzad. Passed on 8 Dec 2026.

SELECT step_order, step, SUM(members) AS members
FROM `wagon-bootcamp-1026.home_ex.mart_h1_funnel_steps`
WHERE member_type = 'new'
GROUP BY step_order, step
ORDER BY step_order;
-- Expected: Paid 27076 · Request 26661 · Confirmed 21680 · Kept 19765 · Trip done 19263
