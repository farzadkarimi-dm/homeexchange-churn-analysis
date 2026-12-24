# Looker Studio: data sources and calculated fields

Report: **HomeExchange: Swap, Stay or Leave?** ([link](https://datastudio.google.com/reporting/69c839a7-8b4c-4bea-bc91-12caa89e3f54)). Owner: Farzad. Data credentials: **Owner's**, so viewers don't need BigQuery access.

**Data sources**
- `wagon-bootcamp-1026.home_ex.mart_member_year` (main source, one row per member-year)
- `wagon-bootcamp-1026.home_ex.mart_h1_funnel_steps` (funnel chart only)

**Data source settings:** `sub_year` and `user_id` are set to **Text**, so a year shows as 2019, not 2,019.

**Why this file exists:** most calculated fields were created **inside charts**, not in the shared data source, because fields added to the shared data source were overwritten when two people edited at the same time. Fields inside charts can't be recovered from BigQuery, so this file is their backup.

## Calculated fields (Engagement pages, H1)

| Field | Where | Formula |
|---|---|---|
| Renewal rate | Data source | `AVG(renew)` (Percent) |
| Stage name | Engagement 1/2: bar chart and renewal-by-stage chart | `CASE WHEN funnel_stage = '0_no_activity' THEN 'No activity' WHEN funnel_stage = '1_requests_only' THEN 'Requests only' WHEN funnel_stage = '2_confirmed_then_canceled' THEN 'Confirmed, then cancelled' WHEN funnel_stage = '3_confirmed_trip_later' THEN 'Trip after renewal date' WHEN funnel_stage = '4_trip_done' THEN 'Trip done' END` |
| Stage order (sort, Min) | Same charts | `CAST(SUBSTR(funnel_stage, 1, 1) AS NUMBER)` |
| Revenue upside (EUR) | Engagement 1/2: € scorecard (filter: New members) | `SUM(1 - kept_swap) * (SUM(renew * kept_swap) / SUM(kept_swap) - SUM(renew * (1 - kept_swap)) / SUM(1 - kept_swap)) * 149` → €201,721 |
| Number of requests | Engagement 2/2: chart 1 (filter: funnel_stage = 1_requests_only) | `CASE WHEN n_requests = 1 THEN '1' WHEN n_requests <= 5 THEN '2-5' WHEN n_requests <= 20 THEN '6-20' WHEN n_requests <= 100 THEN '21-100' ELSE '100+' END` |
| Requests sort (Min) | Same chart | `CASE WHEN n_requests = 1 THEN 1 WHEN n_requests <= 5 THEN 2 WHEN n_requests <= 20 THEN 3 WHEN n_requests <= 100 THEN 4 ELSE 5 END` |
| Swap status | Engagement 2/2: chart 2 (filter: New members) | `CASE WHEN kept_swap = 1 THEN 'With a swap that happened' ELSE 'Without one' END` |
| Share helped | Parameter (data source): Number, range 0–100, default 25 | Slider control |
| Extra revenue per year | Engagement 2/2: gauge (filter: New members, axis 0–202,000) | Revenue upside formula above `* Share helped / 100` |

## Filters

| Filter | Condition |
|---|---|
| New members | `first_subscription = 1` |
| New + kept swap | `first_subscription = 1` and `kept_swap = 1` |
| New + no kept swap | `first_subscription = 1` and `kept_swap = 0` |
| Requests only | `funnel_stage = 1_requests_only` |
| Funnel: new members | `member_type = new` (on `mart_h1_funnel_steps`) |

## Rules for editing the report
- Don't rename or delete fields in the data source; add new calculated fields instead.
- Filter H2 charts to new members (H2 columns are empty for returning members).
- Compare acquisition channels (H4) on first-year members only.
- Line charts may start at 30% (the lowest value is above that); bar and column charts start at 0%.

The other pages' charts (Acquisition, Activation, Retention) were built by their owners. Their fields are not listed here.

**Acquisition page (24 Dec 2026):** the chart "Renewal rate by acquisition channel" now uses the **New members** filter, so channels are compared on first-year members only, as on the Findings page.
