-- 06_build_mart_member_year.sql
-- What:  joins the four hypothesis marts into one table, one row per member-year (96,741 rows).
--        This is the main data source of the Looker Studio report.
-- Where: BigQuery console, project wagon-bootcamp-1026. Run after the four marts are built and tested.
-- Who:   Farzad (team lead), 7 Dec 2026
-- Why:   one table = the same members and the same totals on every dashboard page.
--        H1 is the base (every member-year); the others join with LEFT JOIN on user_id + subscription_date.
--        H2 columns are empty for the 69,665 returning member-years: H2 only covers first years.

CREATE OR REPLACE TABLE `wagon-bootcamp-1026.home_ex.mart_member_year` AS
SELECT
  -- who and when
  h1.user_id,
  h1.subscription_date,
  h1.sub_year,
  h1.country,
  h1.first_subscription,
  IF(h1.first_subscription = 1, 'new', 'returning') AS member_type,
  h1.tenure_years,
  -- outcome
  h1.renew,
  1 - h1.renew AS non_renew,
  -- H1 funnel (Farzad)
  h1.n_requests, h1.n_requests_sent, h1.n_requests_received,
  h1.n_confirmed, h1.n_not_canceled, h1.n_trips_done,
  h1.funnel_stage,
  CASE h1.funnel_stage
    WHEN '0_no_activity' THEN 'no activity'
    WHEN '1_requests_only' THEN 'requests only'
    WHEN '2_confirmed_then_canceled' THEN 'confirmed then cancelled'
    WHEN '3_confirmed_trip_later' THEN 'trip booked for later'
    WHEN '4_trip_done' THEN 'trip done'
  END AS stage_label,
  -- 1/0 columns for the cumulative funnel chart
  IF(h1.funnel_stage != '0_no_activity', 1, 0) AS reached_request,
  IF(h1.funnel_stage IN ('2_confirmed_then_canceled', '3_confirmed_trip_later', '4_trip_done'), 1, 0) AS reached_confirmed,
  IF(h1.funnel_stage IN ('3_confirmed_trip_later', '4_trip_done'), 1, 0) AS kept_swap,
  IF(h1.funnel_stage = '4_trip_done', 1, 0) AS reached_trip_done,
  -- H2 aha moment (Helen) - empty for returning members, as expected
  h2.first_confirmed_date, h2.days_to_first_swap,
  h2.n_confirmed_y1, h2.n_trips_done_y1,
  h2.swap_count_bucket, h2.timing_bucket,
  -- H3 member types (Joshua)
  h3.n_hosted, h3.n_guested, h3.n_reciprocal,
  h3.member_role, h3.own_home_type, h3.own_residence_type, h3.tenure_bucket,
  -- H4 acquisition (Arpi)
  h4.referral, h4.promotion, h4.acquisition_channel, h4.promo_type,
  h4.payment_plan, h4.installment_status
FROM `wagon-bootcamp-1026.home_ex.mart_h1_member_funnel` AS h1
LEFT JOIN `wagon-bootcamp-1026.home_ex.mart_h2_first_year` AS h2
  ON h2.user_id = h1.user_id AND h2.subscription_date = h1.subscription_date
LEFT JOIN `wagon-bootcamp-1026.home_ex.mart_h3_member_types` AS h3
  ON h3.user_id = h1.user_id AND h3.subscription_date = h1.subscription_date
LEFT JOIN `wagon-bootcamp-1026.home_ex.mart_h4_acquisition` AS h4
  ON h4.user_id = h1.user_id AND h4.subscription_date = h1.subscription_date;
