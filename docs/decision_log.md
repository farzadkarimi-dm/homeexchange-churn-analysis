# Decision log

One line per decision: what we decided, why, who.

| Date | Decision | Why | Who |
|---|---|---|---|
| 2026-11-30 | One shared BigQuery dataset `home_ex`; no personal copies | Avoid 4 versions of the data | Team |
| 2026-12-01 | Clean once in shared tables (completeness, consistency, correctness, conformity); each person adds coherence and relevance for their own question | Same numbers for everyone | Farzad |
| 2026-12-01 | Impossible stay dates (before 2018 or after 2024) set to NULL, rows kept | Requests still happened; only the dates are wrong | Farzad |
| 2026-12-01 | Exchange rows flagged (3,146), not deleted; marts use `quality_flag = 'ok'` | Keep the full picture, analyse only clean rows | Farzad |
| 2026-12-01 | Leave `????` place names as they are | Export issue; no question uses city or region | Farzad |
| 2026-12-01 | Drop members with 2+ subscriptions in the same year (1,466 member-years, ~3.5% of raw rows) | Mixed causes (41% within 7 days, 33% more than 60 days apart); would double-count swaps. They renew less (58% vs 67%), so overall renewal moves 66.3% to 66.6%. Noted as a limitation | Team |
| 2026-12-01 | Keep the 10 `first_flag_mismatch` rows | Too few to matter | Team |
| 2026-12-01 | Count swaps by `conversation_id`, never by rows | A reciprocal swap is 2 rows | Team |
| 2026-12-01 | H1: swaps confirmed after the member-year count as requests only | They belong to the next year | Farzad |
| 2026-12-02 | Successful swap = confirmed inside the member-year and not cancelled (H1, H3); H2 counts confirmed swaps | Requests are not stays; only ~3% become a swap | Team |
| 2026-12-02 | Accept 107 member-years with `first_subscription = 0` but `tenure_years = 0` | Source data inconsistency (0.1%), not fixable | Team |
| 2026-12-02 | Keep `guest_count = 0` rows (16%) and don't use the column | Meaning of 0 unclear; no question needs it | Team |
| 2026-12-02 | Keep mass-requesters (thousands of requests a year) | Real paying members; use medians for request counts | Farzad |
| 2026-12-02 | Lowercase labels in every mart; `renew` always 0/1 | Dashboard filters must match across tables | Team |
| 2026-12-02 | H4: `promo_type` separates promos at joining (1,240) from promos at renewal (998); channels compared on first subscriptions only | Renewal promos are retention offers, not acquisition | Arpi, Farzad |
| 2026-12-02 | Tables renamed to stg_ / int_ / mart_ after all tests passed | Clean stage finished; names show the data model | Farzad |
| 2026-12-07 | Built `mart_member_year` by joining the four marts on user_id + subscription_date (H1 as base, LEFT JOINs); added `member_type`, `non_renew`, `stage_label` and 1/0 funnel columns (`reached_request`, `reached_confirmed`, `kept_swap`, `reached_trip_done`) | One data source for Looker Studio, so every page shows the same members and totals. Tests passed: 96,741 rows, funnel matches H1, marts agree on renew | Farzad |
| 2026-12-08 | Built `mart_h1_funnel_steps` (one row per funnel step × year × member type) | The Looker Studio funnel chart needs steps as rows | Farzad |
| 2026-12-08 | Looker Studio calculated fields are created inside charts, not in the shared data source (list in `docs/looker_fields.md`) | Fields added to the shared data source were overwritten when two people edited at the same time | Farzad |
| 2026-12-08 | Say "non-renewal rate", not "churn" | `renew` only covers the next year, and members may come back later | Team |
| 2026-12-10 | Final message of the report: "the successful swap is what keeps members", with three next steps. Confirmed swap = both members said yes; successful swap = confirmed and never cancelled | All four hypotheses point to the first swap | Team |
| 2026-12-23 | The H2, H3 and H4 SQL in `sql/<name>/` is the final version that built the tables on 2 Dec. Arpi's first draft (`sql/arpi/Data Cleaning`, old `clean_` table names) is kept as she pushed it | Anyone rerunning `01`–`03` gets the same numbers as the dashboard | Farzad |
| 2026-12-24 | Acquisition page: the renewal-by-channel chart now uses first-year members only, and its text was rewritten | It contradicted the Findings page (all member-years: full price best; first-year: full price lowest). Comparing channels on first subscriptions was the agreed rule | Farzad |
