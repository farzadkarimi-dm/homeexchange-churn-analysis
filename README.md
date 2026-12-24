# Swap, Stay or Leave? What makes HomeExchange members renew

Le Wagon Data Analytics bootcamp final group project (Berlin, batch 2402), 30 Nov – 11 Dec 2026. Presented as **"Home Exchange: The Retention Affair"**.

> Le Wagon Data Analytics bootcamp final group project. Not affiliated with HomeExchange. Data provided by HomeExchange through Le Wagon; logos and images belong to HomeExchange.

**Dashboard:** [Looker Studio report](https://datastudio.google.com/reporting/69c839a7-8b4c-4bea-bc91-12caa89e3f54) (we presented from it on demo day) · PDF backup: [dashboard/](dashboard/)

## Business problem
[HomeExchange](https://www.homeexchange.com/) is a home-swap platform: members stay in each other's homes instead of paying for hotels. Signing up is free; members pay **€149 a year** once they lock in their first swap.

About **1 in 3 subscriptions don't renew**, and each one is €149 lost every year. HomeExchange doesn't know why: swap volume alone doesn't explain it.

## Question
**What makes a member renew?**

| # | Hypothesis | Owner |
|---|---|---|
| H1 | **Funnel (Engagement):** members drop off when requests never turn into a swap that happens | Farzad (team lead) |
| H2 | **Aha moment (Activation):** members who get their first swap in year one renew much more | Helen |
| H3 | **Who stays (Retention):** hosts renew more than guest-only members; loyal members more than first-year ones | Joshua |
| H4 | **Acquisition (bonus):** referred and promo members renew more than full-price members | Arpi |

Funnel analysed: subscribed → request → swap confirmed → not cancelled → trip done → renewed

Two kinds of swap matter here:
- **Confirmed swap:** both members said yes. It can still be cancelled.
- **Successful swap:** confirmed, never cancelled, so it went ahead.

We say **non-renewal rate**, not "churn": the data only shows whether a member renewed the next year, and some come back later.

## Key findings
**One message from all four analyses: the successful swap is what keeps members.**

- **H1 Engagement (Farzad):** new members with a successful swap renew **59.5%**; new members without one, **41.0%** (+18.5 points, p < 0.001). The biggest leak is between request and confirmed swap: 4,981 new members never get a swap agreed, and about 40% of them renew. Sending more requests doesn't help (renewal stays flat at about 40% from 1 to 100+ requests). The gap holds every year (2019, 2020, 2021). Members with a trip booked after their renewal date renew most (78.5% of new members, 86.8% of returning ones). Value: up to about **€200k a year** (upper bound, association not proof).
- **H2 Activation (Helen):** 5,385 new members (20%) had no swap in year one and renewed **39.9%**; new members with a swap renewed **57–64%**.
- **H3 Retention (Joshua):** in all member-years, "host and guest" members renew 79.0% and "no swap" 57.3%. In year one, members who host (alone or as well as staying elsewhere) have 2.5 to 3.3 times the odds of renewing compared with no swap; staying as a guest only makes no clear difference (odds ratio 1.06, 95% CI 0.99–1.14). Loyal members renew more: non-renewal is 45.6% in year 1, 36.2% in year 2, 26.1% in year 3+.
- **H4 Acquisition (Arpi):** among first-year members, referred + promo renew **66.3%** (279 members) and full price **53.8%** (21,511). The promo groups are small, so this is an early but promising sign, not a proven result.

## Recommendations and next steps
1. **Run a pilot:** help a group of new members get their first successful swap, then compare their renewal with everyone else's.
2. **Watch one number every month:** how many first requests turn into a confirmed swap.
3. **Get members to book their next swap before renewal.** Members with a trip booked after their renewal date renew most (79% of new members, 87% of returning members).

**Limits:** these are associations, not proof of cause (motivated members may both swap and renew). Renewal data covers 2019–2021 only. The € value is an upper bound and doesn't subtract the cost of creating those swaps.

## Data
Provided by HomeExchange through Le Wagon, stored in Google BigQuery (project `wagon-bootcamp-1026`, dataset `home_ex`). **Raw data is not included in this repo.**

| Raw table | Rows | What it holds |
|---|---|---|
| `subscription` | ~100k | One row per member per subscription year: renewal flag, referral, promotion, payment plan, country (2019–2021) |
| `exchange` | ~12M | Swap requests: guest, host, dates, confirmed/cancelled, home details |

## Data model
Built in BigQuery in four layers. Cleaning follows a 6-step checklist (6C: completeness, consistency, correctness, conformity, coherence, contextual relevance): the first four run once in staging, the last two per question in the marts.

```
RAW              STAGING              INTERMEDIATE            MARTS (one per question)      FINAL
exchange     ->  stg_exchange     ->  int_member_exchange ->  mart_h1_member_funnel  --+
subscription ->  stg_subscription ----------------------->    mart_h2_first_year     --+-> mart_member_year -> Looker Studio
                                                              mart_h3_member_types   --+        |
                                                              mart_h4_acquisition    --+        +-> mart_h1_funnel_steps (funnel chart)
```

| Table | Grain | Rows |
|---|---|---|
| `stg_exchange` | one row per exchange request | 11,969,751 |
| `stg_subscription` | one row per member-year | 96,741 |
| `int_member_exchange` | one row per member per exchange (guest or host) | 23,933,210 |
| `mart_h1_member_funnel` | one row per member-year | 96,741 |
| `mart_h2_first_year` | one row per first subscription | 27,076 |
| `mart_h3_member_types` | one row per member-year | 96,741 |
| `mart_h4_acquisition` | one row per member-year | 96,741 |
| `mart_member_year` | one row per member-year, all four marts joined | 96,741 |
| `mart_h1_funnel_steps` | one row per funnel step × year × member type | 30 |

Columns, definitions and known data issues: [docs/data_dictionary.md](docs/data_dictionary.md). Every cleaning decision: [docs/decision_log.md](docs/decision_log.md). Looker Studio formulas: [docs/looker_fields.md](docs/looker_fields.md).

## How to rebuild the tables
Run the SQL files in this order in the BigQuery console. Each build file has a test file right after it, with the expected results written in the comments.

1. `sql/shared/00_exploration.sql` (optional: first look at the raw tables)
2. `sql/shared/01` → `05` (staging, intermediate, tests, rename)
3. One mart per person: `sql/farzad/01–03`, `sql/helen/01–03`, `sql/joshua/01–03`, `sql/arpi/01–03`
4. `sql/shared/06_build_mart_member_year.sql` → `07_tests_mart_member_year.sql`
5. `sql/farzad/04_build_funnel_steps.sql` → `05_tests_funnel_steps.sql`

## Tech stack
Google BigQuery (SQL) · Python (pandas, scipy, statsmodels, matplotlib, plotly) · Looker Studio · GitHub

## Repo structure
```
docs/         project brief, data dictionary, decision log, Looker Studio fields
sql/shared/   exploration, staging + intermediate tables, their tests, the merged table
sql/<name>/   each team member's mart: build, tests, first results
              (sql/arpi/ also keeps Arpi's first draft, "Data Cleaning", as she pushed it)
notebooks/    Python notebooks with the statistical tests (H1 Farzad, H3 Joshua)
dashboard/    Looker Studio link and PDF of every page
slides/       not used: we presented from the Looker Studio report (see dashboard/)
```

## Team
| Name | Role | GitHub |
|---|---|---|
| Farzad Karimi | Team lead, Engagement (H1), Looker Studio report owner | [@farzadkarimi-dm](https://github.com/farzadkarimi-dm) |
| Helen Wanli | Activation (H2) | |
| Joshua Bollmeyer | Retention (H3) | |
| Arpine Hakobyan | Acquisition (H4), dashboard design lead | [@arpi9666](https://github.com/arpi9666) |
