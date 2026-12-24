-- 04_build_funnel_steps.sql
-- What:  helper table for the Looker Studio funnel chart: one row per funnel step x year x member type (30 rows).
-- Where: BigQuery console, project wagon-bootcamp-1026. Run after sql/shared/06_build_mart_member_year.sql.
-- Who:   Farzad, 8 Dec 2026
-- Why:   the Looker Studio funnel chart needs each step as a row; mart_member_year has steps as columns.

CREATE OR REPLACE TABLE `wagon-bootcamp-1026.home_ex.mart_h1_funnel_steps` AS
WITH base AS (
  SELECT
    CAST(sub_year AS STRING) AS sub_year,
    member_type,
    reached_request,
    reached_confirmed,
    kept_swap,
    reached_trip_done
  FROM `wagon-bootcamp-1026.home_ex.mart_member_year`
)
SELECT sub_year, member_type, 1 AS step_order, 'Paid' AS step, COUNT(*) AS members
FROM base GROUP BY sub_year, member_type
UNION ALL
SELECT sub_year, member_type, 2, 'Request', SUM(reached_request)
FROM base GROUP BY sub_year, member_type
UNION ALL
SELECT sub_year, member_type, 3, 'Confirmed', SUM(reached_confirmed)
FROM base GROUP BY sub_year, member_type
UNION ALL
SELECT sub_year, member_type, 4, 'Kept', SUM(kept_swap)
FROM base GROUP BY sub_year, member_type
UNION ALL
SELECT sub_year, member_type, 5, 'Trip done', SUM(reached_trip_done)
FROM base GROUP BY sub_year, member_type;
