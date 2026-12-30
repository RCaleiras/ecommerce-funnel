# Data quality (checked 2026-12-30)

Source: `bigquery-public-data.ga4_obfuscated_sample_ecommerce`, 92 days, 4,295,584 events, 270,154 visitors, 360,129 sessions.
The number in brackets is the query in `sql/profiling/`.

## What is sound
- Every day exists, every event has a visitor and a session, and no event is repeated [01].
- Device is never masked; country is masked for under 1% of visitors [05].
- The value of a purchase matches the sum of its products, within a dollar, in 5,153 of 5,692 cases; 450 more are zero on both sides [07].

## What is not, and the decision
| # | Problem | Evidence | Decision |
|---|---|---|---|
| 1 | "Add to cart" is almost not recorded before 2020-11-26 | 0 to 4 events a day up to 15 Nov, partial until 25 Nov; from 26 Nov, 229 or more every day [08, 13] | Funnel questions use 2020-11-26 to 2021-01-31 (67 days). Using all 92 days would invent a loss at the cart |
| 2 | "Product seen" (`view_item`) also fires on category and search pages | About 63% of those events are on such pages, with a list of 12 products each [10, 14] | A product page is a `view_item` with an empty product list |
| 3 | Half of the carts have no product page in the same session | 7,605 of 14,578 sessions [16] | The product page is not a compulsory step. The funnel starts at the cart; product pages are analysed apart |
| 4 | "Shipping" is recorded together with "checkout" | 9,715 and 9,714 visitors [04] | One step, not two |
| 5 | The channel changes for the same visitor | 71% of buyers have two or more channels [11]; never inside one session [15] | Channel is analysed by session, never by visitor |
| 6 | Channel is masked for 19% of visitors and 24% of buyers | [05] | Kept as "Unknown" and shown, not spread over the others |
| 7 | Orders sent more than once | 314 orders, about USD 22,000 counted twice [02, 12] | Same visitor and same order number = one order |
| 8 | 906 purchases with no order number, 450 of them with no value | Mostly 1 to 11 Nov and 26 to 31 Jan [02, 08] | They count as purchases; the 450 are left out of the average order |
| 9 | No shipping or refund amounts | Both total zero | Assumptions, if needed |
| 10 | The product seen has no code, only a page address | Matching by name links 72% of product page views and 67% of sales [17] | Question 3 covers the linked products and states the share. To improve before answering it |

## Effect on the headline figures
| | As recorded | After the decisions |
|---|---|---|
| Orders | 5,692 | 5,372 |
| Sales | USD 362,165 | USD 340,647 |
| Average order | | USD 69.21 (4,922 orders with a value) |

## The funnel on the 67 sound days (sessions) [16]
| Step | Sessions that recorded it | Stopped before the next step |
|---|---|---|
| Cart | 14,578 | 8,908 (61%) |
| Checkout | 7,433 | 2,482 (33%) |
| Payment details | 4,952 | 1,327 (27%) |
| Purchase | 3,626 | |

A session can start a checkout with no cart event of its own (for example, a cart filled in an earlier visit), so the steps do
not subtract exactly. A session that stops may also buy in a later one: the 61% is an upper limit of what is lost, to be
refined by following the visitor over the next days.
