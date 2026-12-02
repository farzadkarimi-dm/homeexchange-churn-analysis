# Swap, Stay or Leave? What makes HomeExchange members renew

Team data analytics project, Le Wagon Data Analytics bootcamp (Berlin, batch 2402), 30 Nov – 11 Dec 2026.

## Business problem
[HomeExchange](https://www.homeexchange.com/) is a home-swap platform: members stay in each other's homes instead of paying for hotels. Signing up is free; members pay **€149 a year** once they lock in their first swap.

About **1 in 3 subscriptions don't renew**, and each one is €149 lost every year. HomeExchange doesn't know why: swap volume alone doesn't explain it.

## Question
**What makes a member renew?**

| # | Hypothesis | Owner |
|---|---|---|
| H1 | **Funnel:** most churn happens when requests never turn into a confirmed swap | Farzad (team lead) |
| H2 | **Aha moment:** members who complete their first swap in year one renew much more | Helen |
| H3 | **Who stays:** hosts renew more than guest-only members; loyal members more than first-year ones | Joshua |
| H4 | **Acquisition (bonus):** referred members renew more than promo members | Arpi |

Funnel analysed: subscribed → request → swap confirmed → not cancelled → trip done → renewed

## Data
Provided by HomeExchange through Le Wagon, stored in Google BigQuery. **Raw data is not included in this repo.**

| Raw table | Rows | What it holds |
|---|---|---|
| `subscription` | 100k | One row per member per subscription year: renewal flag, referral, promotion, payment plan, country |
| `exchange` | ~12M | Swap requests: guest, host, dates, confirmed/cancelled, home details |

## Data model
Built in BigQuery in three layers. Cleaning follows a 6-step checklist (completeness, consistency, correctness, conformity, coherence, contextual relevance): the first four run once in staging, the last two per question in the marts.

```
RAW              STAGING              INTERMEDIATE            MARTS (one per question)
exchange     ->  stg_exchange     ->  int_member_exchange ->  mart_h1_member_funnel
subscription ->  stg_subscription ----------------------->    mart_h2_first_year
                                                              mart_h3_member_types
                                                              mart_h4_acquisition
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

Columns, definitions and known data issues: [docs/data_dictionary.md](docs/data_dictionary.md). Every cleaning decision: [docs/decision_log.md](docs/decision_log.md).

## Tech stack
Google BigQuery (SQL) · Python (pandas, scipy) · Looker Studio · GitHub

## Repo structure
```
docs/         project brief, data dictionary, decision log
sql/shared/   staging + intermediate tables, their tests, the rename step
sql/<name>/   each team member's mart: build, tests, first results
notebooks/    Python notebooks (statistical tests)
dashboard/    Looker Studio link and screenshots
slides/       final presentation (PDF)
```

## Key findings
_To be added after the analysis (Dec 7)._

## Recommendations
_To be added (Dec 8)._

## Team
| Name | Role | GitHub |
|---|---|---|
| Farzad Karimi | Team lead, funnel analysis (H1) | [@farzadkarimi-dm](https://github.com/farzadkarimi-dm) |
| Helen | Aha moment (H2) | |
| Joshua | Member types (H3) | |
| Arpi | Acquisition (H4) and dashboard | |
