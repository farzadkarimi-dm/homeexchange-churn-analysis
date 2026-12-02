-- int_member_exchange: one row per member per exchange, with their role (guest or host)
-- input:  home_ex.stg_exchange
-- output: home_ex.int_member_exchange

CREATE OR REPLACE TABLE `wagon-bootcamp-1026.home_ex.int_member_exchange` AS
SELECT
  guest_user_id AS user_id, 'guest' AS role,
  conversation_id, exchange_id, exchange_type,
  creator_id = guest_user_id AS is_creator,
  created_date, finalized_date, canceled_date, start_date, end_date,
  home_type, residence_type, host_country
FROM `wagon-bootcamp-1026.home_ex.stg_exchange`
WHERE quality_flag = 'ok'

UNION ALL

SELECT
  host_user_id AS user_id, 'host' AS role,
  conversation_id, exchange_id, exchange_type,
  creator_id = host_user_id AS is_creator,
  created_date, finalized_date, canceled_date, start_date, end_date,
  home_type, residence_type, host_country
FROM `wagon-bootcamp-1026.home_ex.stg_exchange`
WHERE quality_flag = 'ok';
