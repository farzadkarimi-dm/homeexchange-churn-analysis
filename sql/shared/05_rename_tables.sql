-- one-time rename after all tests passed (2 Dec 2026)
ALTER TABLE `wagon-bootcamp-1026.home_ex.clean_exchange` RENAME TO stg_exchange;
ALTER TABLE `wagon-bootcamp-1026.home_ex.clean_subscription` RENAME TO stg_subscription;
ALTER TABLE `wagon-bootcamp-1026.home_ex.clean_member_exchange` RENAME TO int_member_exchange;
ALTER TABLE `wagon-bootcamp-1026.home_ex.clean_h1_member_funnel` RENAME TO mart_h1_member_funnel;
ALTER TABLE `wagon-bootcamp-1026.home_ex.clean_h2_first_year` RENAME TO mart_h2_first_year;
ALTER TABLE `wagon-bootcamp-1026.home_ex.clean_h3_member_types` RENAME TO mart_h3_member_types;
ALTER TABLE `wagon-bootcamp-1026.home_ex.clean_h4_acquisition` RENAME TO mart_h4_acquisition;
