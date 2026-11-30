# Data dictionary and shared definitions

Dataset: `wagon-bootcamp-1026.home_ex`

## subscription
| Column | Meaning |
|---|---|
| subscription_date | Date of this subscription |
| user_id | Member id |
| renew | 1 = re-subscribed the following year |
| first_subscription_date | Date of the member's first ever subscription |
| first_subscription | 1 = this is the member's first subscription |
| referral | 1 = member was sponsored (referred) |
| promotion | 1 = member had a promotion for this subscription |
| payment3x | 1 = paid in 3 instalments |
| payment2 / payment3 | 1 = 2nd / 3rd instalment paid |
| country, region, department, city | Member location |

## exchange
| Column | Meaning |
|---|---|
| conversation_id | One conversation = one exchange request |
| exchange_id | Exchange id (a reciprocal swap creates two exchanges for one conversation) |
| created_at | Date the request was created |
| creator_id | Member who sent the request |
| guest_user_id / host_user_id | Guest and host member ids |
| finalized_at | Date the exchange was finalized (null = request not successful) |
| canceled_at | Date a finalized exchange was cancelled |
| start_on / end_on | Requested dates of the stay |
| guest_count / night_count | People coming / number of nights |
| user_cancellation_id | Member who cancelled |
| exchange_type | Guest Points or reciprocal |
| home_type / residence_type / capacity | House or apartment / main or secondary / max people |
| country, region, department, city | Host home location |

## Shared definitions (agree on Day 2)
| Term | Definition |
|---|---|
| Renewed | _to agree_ |
| Finalized swap | _to agree_ |
| Active member | _to agree_ |
| Member-year | _to agree_ |

## Known traps
- Reciprocal swaps: count requests by `conversation_id`, not by exchange rows.
- `exchange` is ~1.8 GB: never `SELECT *`; select only needed columns.
