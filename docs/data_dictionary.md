# Data dictionary and shared definitions

Dataset: `wagon-bootcamp-1026.home_ex`

## Shared definitions

| Term | Definition |
|---|---|
| Member-year | One row of `stg_subscription`: one member, one subscription year, one renewal decision |
| Window end | `subscription_date` + 1 year (end of the member-year) |
| Activity window | Requests created from `subscription_date` until `window_end`. For first subscriptions it starts 30 days earlier, because members pay when they find their first swap |
| Request | One `conversation_id` |
| Real swap | Confirmed inside the member-year (`finalized_date` before `window_end`) and not cancelled |
| Trip done | Real swap whose stay ended (`end_date`) before `window_end` |
| Renewed | `renew = 1` |

## Tables

### stg_exchange (one row per exchange request)
| Column | Meaning |
|---|---|
| conversation_id | One conversation = one request (a reciprocal swap has 2 exchange rows per conversation) |
| exchange_id | Unique exchange id |
| creator_id | Member who sent the request |
| guest_user_id / host_user_id | Guest and host |
| created_date | Date the request was created |
| finalized_date | Date confirmed (NULL = never confirmed) |
| canceled_date | Date a confirmed swap was cancelled |
| start_date / end_date | Requested stay dates (impossible dates set to NULL) |
| guest_count / night_count | People / nights (0 is common; meaning unclear) |
| exchange_type | RECIPROCAL or NON_RECIPROCAL (Guest Points) |
| home_type / residence_type / capacity | Host home details |
| host_country / host_region / host_department / host_city | Host home location ('Unknown' if missing) |
| quality_flag | 'ok', 'canceled_not_finalized', 'end_before_start', 'self_swap', 'creator_not_party' |

### stg_subscription (one row per member-year)
| Column | Meaning |
|---|---|
| user_id, subscription_date | The member-year |
| renew | 1 = re-subscribed the following year |
| first_subscription_date / first_subscription | Member's first subscription; 1 = this is it |
| referral / promotion | 1 = sponsored / had a promotion |
| payment3x / payment2 / payment3 | Paid in 3 instalments / 2nd and 3rd instalment paid |
| country, region, department, city | Member location ('UNKNOWN' / 'Unknown' if missing) |
| sub_year, window_end, tenure_years | Helper columns |
| quality_flag | 'ok' or 'first_flag_mismatch' (10 rows, kept) |

### int_member_exchange (one row per member per exchange)
Every exchange appears twice: once for the guest (`role = 'guest'`), once for the host (`role = 'host'`). Built from `stg_exchange` rows with `quality_flag = 'ok'`. Columns: user_id, role, conversation_id, exchange_id, exchange_type, is_creator, created_date, finalized_date, canceled_date, start_date, end_date, home_type, residence_type, host_country.

### Marts
| Table | Owner | Key columns |
|---|---|---|
| mart_h1_member_funnel | Farzad | n_requests, n_confirmed, n_not_canceled, n_trips_done, n_flagged_rows, funnel_stage |
| mart_h2_first_year | Helen | first_confirmed_date, days_to_first_swap, n_confirmed_y1, n_trips_done_y1, swap_count_bucket, timing_bucket |
| mart_h3_member_types | Joshua | n_hosted, n_guested, n_reciprocal, member_role, own_home_type, own_residence_type, tenure_bucket |
| mart_h4_acquisition | Arpi | acquisition_channel, promo_type, payment_plan, installment_status |

All labels are lowercase. `renew` is always 0/1.

## Known data issues
- A reciprocal swap creates 2 exchange rows: always count with `COUNT(DISTINCT conversation_id)`.
- Only about 3% of requests become a confirmed swap; a few members send thousands of requests a year. Use medians for request counts.
- Raw stay dates ranged from year 0002 to 2566; impossible dates are NULL in staging.
- Some host place names show `????` (non-Latin characters lost in the export).
- 107 member-years have `first_subscription = 0` but `tenure_years = 0` (source inconsistency, 0.1%).
