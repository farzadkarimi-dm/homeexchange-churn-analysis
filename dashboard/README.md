# Dashboard

**Looker Studio report:** [Home Exchange: The Retention Affair](https://datastudio.google.com/reporting/69c839a7-8b4c-4bea-bc91-12caa89e3f54)

We presented from this report on demo day (11 Dec 2026), so it is also our slide deck.

**PDF backup of every page:** [HomeExchange_Swap_Stay_or_Leave_dashboard.pdf](HomeExchange_Swap_Stay_or_Leave_dashboard.pdf). The live report reads BigQuery through the owner's account, so the PDF is the copy that will always open.

## Pages

| # | Page | What it shows | Owner |
|---|---|---|---|
| 1 | Cover | The question: what makes HomeExchange members stay, and what makes them leave? | Team |
| 2 | "The Holiday" 20th Anniversary | Why HomeExchange is well known (screenshot of HomeExchange's own blog) | Team |
| 3 | Company Background | How HomeExchange works: subscribe, swap, confirmed | Team |
| 4 | Executive Summary | 96.7K subscriptions, 66.7% renewal, 33.3% non-renewal, and the member journey from acquisition to revenue | Team |
| 5 | Acquisition | H4: renewal of first-year members by how they joined (referral, promo, full price) | Arpine |
| 6 | Activation | H2: first swap in year one, number of swaps and timing | Helen |
| 7 | Retention | H3: hosts, guests and loyal members | Joshua |
| 8 | Engagement: Where do new members get stuck? | H1: funnel of new members, renewal by furthest step, € value | Farzad |
| 9 | Engagement: What would actually keep new members? | H1: more requests don't help, the gap holds every year, € calculator | Farzad |
| 10 | Findings & Recommendation | What we found and what to do, one card per part of the journey | Team |
| 11 | Insight and Next Steps | "The successful swap is what keeps members", three next steps, and the two swap definitions | Team |
| 12 | Closing page | A photo from HomeExchange's Facebook page and a link to this GitHub repo | Team |

**Confirmed swap:** both members said yes. **Successful swap:** confirmed and never cancelled.

## Data sources
- `mart_member_year` (main source, built by `sql/shared/06_build_mart_member_year.sql`)
- `mart_h1_funnel_steps` (funnel chart, built by `sql/farzad/04_build_funnel_steps.sql`)

Calculated fields and filters: [docs/looker_fields.md](../docs/looker_fields.md).

## Image sources
Logos and images belong to HomeExchange.
- Page 2: screenshot of the HomeExchange blog post [The Holiday and HomeExchange](https://www.homeexchange.com/blog/the-holiday-and-homeexchange/) (21 Dec 2023).
- Page 12: photo from HomeExchange's Facebook page.
