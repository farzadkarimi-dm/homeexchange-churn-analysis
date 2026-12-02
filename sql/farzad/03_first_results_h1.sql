-- first results for H1

-- renewal rate per funnel stage, new vs returning members
SELECT
  funnel_stage,
  COUNTIF(first_subscription = 1) AS new_members,
  ROUND(AVG(IF(first_subscription = 1, renew, NULL)), 3) AS new_renew_rate,
  COUNTIF(first_subscription = 0) AS returning_members,
  ROUND(AVG(IF(first_subscription = 0, renew, NULL)), 3) AS returning_renew_rate
FROM `wagon-bootcamp-1026.home_ex.mart_h1_member_funnel`
GROUP BY funnel_stage
ORDER BY funnel_stage;

-- spread of requests per member-year (use the median, not the average)
SELECT
  APPROX_QUANTILES(n_requests, 100)[OFFSET(50)] AS p50,
  APPROX_QUANTILES(n_requests, 100)[OFFSET(90)] AS p90,
  APPROX_QUANTILES(n_requests, 100)[OFFSET(99)] AS p99,
  MAX(n_requests) AS max_requests
FROM `wagon-bootcamp-1026.home_ex.mart_h1_member_funnel`;
