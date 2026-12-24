# Data dictionary and shared definitions

Dataset: `wagon-bootcamp-1026.home_ex`

## Shared definitions

| Term | Definition |
|---|---|
| Member-year | One row of `stg_subscription`: one member, one subscription year, one renewal decision |
| Window end | `subscription_date` + 1 year (end of the member-year) |
| Activity window | Requests created from `subscription_date` until `window_end`. For first subscriptions it starts 30 days earlier, because members pay when they find their first swap |
| Request | One `conversation_id` |
| Confirmed swap | Both members said yes: `finalized_date` filled and before `window_end`. It can still be cancelled |
| Successful swap (`kept_swap`) | Confirmed inside the member-year and never cancelled, so it went ahead |
| Trip done | Successful swap whose stay ended (`end_date`) before `window_end` |
| Renewed | `renew = 1` |
| Non-renewal rate | Share of member-years with `renew = 0`. We don't call it "churn": the data only covers the next year |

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

### mart_member_year (one row per member-year, 96,741 rows)
The four marts joined on `user_id` + `subscription_date` (H1 as base, LEFT JOINs). It is the main data source of the Looker Studio report. Built by `sql/shared/06_build_mart_member_year.sql`.

It holds every column of the four marts above, plus these new ones:

| Column | Meaning |
|---|---|
| member_type | 'new' (first_subscription = 1) or 'returning' |
| non_renew | 1 = did not renew (`1 - renew`); its average is the non-renewal rate |
| stage_label | `funnel_stage` in plain words: 'no activity', 'requests only', 'confirmed then cancelled', 'trip booked for later', 'trip done' |
| reached_request | 1 = reached at least the request step |
| reached_confirmed | 1 = reached at least a confirmed swap |
| kept_swap | 1 = a successful swap: confirmed and never cancelled (stage 3 or 4) |
| reached_trip_done | 1 = the trip happened inside the year |

**Empty on purpose:**
- The six H2 columns (first_confirmed_date, days_to_first_swap, n_confirmed_y1, n_trips_done_y1, swap_count_bucket, timing_bucket) are empty for the **69,665 returning member-years**, because H2 only covers first years. Filter `member_type = 'new'` on H2 charts; never replace these empties with 0.
- `own_home_type` and `own_residence_type` are empty when the member didn't host that year.

**H1 vs H2:** H1 counts a swap only after a date check (C5) and only if it wasn't cancelled; H2 counts a swap as soon as it's confirmed. Each is right for its own question, so never mix H1 and H2 columns in one chart.

### mart_h1_funnel_steps (30 rows)
Helper table for the Looker Studio funnel chart, which needs one row per step. Built by `sql/farzad/04_build_funnel_steps.sql` from `mart_member_year`.

| Column | Meaning |
|---|---|
| sub_year | 2019, 2020, 2021 (text) |
| member_type | 'new' or 'returning' |
| step_order | 1 to 5 (keeps the funnel in order) |
| step | 'Paid', 'Request', 'Confirmed', 'Kept', 'Trip done' |
| members | Member-years that reached at least this step |

## Known data issues
- A reciprocal swap creates 2 exchange rows: always count with `COUNT(DISTINCT conversation_id)`.
- Only about 3% of requests become a confirmed swap; a few members send thousands of requests a year. Use medians for request counts.
- Raw stay dates ranged from year 0002 to 2566; impossible dates are NULL in staging.
- Some host place names show `????` (non-Latin characters lost in the export).
- 107 member-years have `first_subscription = 0` but `tenure_years = 0` (source inconsistency, 0.1%).
- 186 member-years hosted but have no home type recorded (accepted in H3).
