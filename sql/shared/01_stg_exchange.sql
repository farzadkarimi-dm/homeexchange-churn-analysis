-- stg_exchange: one row per exchange request, cleaned
-- input:  home_ex.exchange (raw)
-- output: home_ex.stg_exchange

CREATE OR REPLACE TABLE `wagon-bootcamp-1026.home_ex.stg_exchange` AS
WITH
-- c1 completeness: need the ids, missing places become 'Unknown'
completeness AS (
  SELECT
    * EXCEPT (country, region, department, city),
    COALESCE(country, 'Unknown') AS host_country,
    COALESCE(region, 'Unknown') AS host_region,
    COALESCE(department, 'Unknown') AS host_department,
    COALESCE(city, 'Unknown') AS host_city
  FROM `wagon-bootcamp-1026.home_ex.exchange`
  WHERE conversation_id IS NOT NULL
    AND exchange_id IS NOT NULL
    AND guest_user_id IS NOT NULL
    AND host_user_id IS NOT NULL
),

-- c2 consistency: all dates as DATE, clean text, fix column name
consistency AS (
  SELECT
    conversation_id, exchange_id, creator_id, guest_user_id, host_user_id, user_cancellation_id,
    created_at AS created_date,
    DATE(finalized_at) AS finalized_date,
    DATE(canceled_at) AS canceled_date,
    start_on AS start_date,
    end_on AS end_date,
    guest_countguest_count AS guest_count,
    night_count,
    capacity,
    UPPER(TRIM(exchange_type)) AS exchange_type,
    LOWER(TRIM(home_type)) AS home_type,
    LOWER(TRIM(residence_type)) AS residence_type,
    UPPER(TRIM(host_country)) AS host_country,
    host_region, host_department, host_city
  FROM completeness
),

-- c3 correctness: impossible values become NULL
correctness AS (
  SELECT
    * REPLACE (
      IF(start_date BETWEEN DATE '2018-01-01' AND DATE '2024-12-31', start_date, NULL) AS start_date,
      IF(end_date BETWEEN DATE '2018-01-01' AND DATE '2024-12-31', end_date, NULL) AS end_date,
      IF(night_count >= 0, night_count, NULL) AS night_count,
      IF(guest_count >= 0, guest_count, NULL) AS guest_count,
      IF(capacity > 0, capacity, NULL) AS capacity
    )
  FROM consistency
),

-- c4 conformity: one row per exchange_id
conformity AS (
  SELECT * EXCEPT (row_nb)
  FROM (
    SELECT *, ROW_NUMBER() OVER (PARTITION BY exchange_id ORDER BY created_date DESC) AS row_nb
    FROM correctness
  )
  WHERE row_nb = 1
)

-- shared flag: marts filter on quality_flag = 'ok'
SELECT
  *,
  CASE
    WHEN canceled_date IS NOT NULL AND finalized_date IS NULL THEN 'canceled_not_finalized'
    WHEN end_date < start_date THEN 'end_before_start'
    WHEN guest_user_id = host_user_id THEN 'self_swap'
    WHEN creator_id NOT IN (guest_user_id, host_user_id) THEN 'creator_not_party'
    ELSE 'ok'
  END AS quality_flag
FROM conformity;
