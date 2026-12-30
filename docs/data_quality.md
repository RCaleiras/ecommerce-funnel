# Data quality (checked 2026-12-30)

Source: `bigquery-public-data.ga4_obfuscated_sample_ecommerce`, 92 days, 4,295,584 events, 270,154 visitors, 360,129 sessions.
The number in brackets is the query in `sql/profiling/`.

## What is sound
- Every day exists, every event has a visitor and a session, and no event is repeated [01].
- The value of a purchase matches the sum of its products, within a dollar, in 5,153 of 5,692 cases; 450 more are zero on both sides [07].

## What is not, and the decision
| # | Problem | Evidence | Decision |
|---|---|---|---|
| 1 | "Add to cart" is almost not recorded before 2020-11-26 | 0 to 4 events a day up to 15 Nov, partial until 25 Nov; from 26 Nov, 229 or more every day [08, 13] | Funnel questions use 2020-11-26 to 2021-01-31 (67 days). Using all 92 days would invent a loss at the cart |
| 2 | "Product seen" (`view_item`) also fires on category and search pages | About 63% of those events are on such pages, with a list of 12 products each [10, 14] | A product page is a `view_item` with an empty product list |
| 3 | Half of the carts have no product page in the same session | 7,605 of 14,578 sessions [16] | The product page is not a compulsory step. The funnel starts at the cart; product pages are analysed apart |
| 4 | "Shipping" is recorded together with "checkout" | 9,715 and 9,714 visitors [04] | One step, not two |
| 5 | The channel changes for the same visitor | 71% of buyers have two or more channels [11]; never inside one session [15] | Channel is read by session, never by visitor. See also problem 14 |
| 6 | Channel is masked for 19% of visitors and 24% of buyers | [05] | Kept as two "Unknown" groups and shown, not spread over the others |
| 7 | Orders sent more than once | 314 orders, about USD 22,000 counted twice [02, 12] | Same visitor and same order number = one order |
| 8 | 906 purchases with no order number, 450 of them with no value | Mostly 1 to 11 Nov and 26 to 31 Jan [02, 08] | They count as purchases; the 450 are left out of the average order |
| 9 | No shipping or refund amounts | Both total zero | Assumptions, if needed |
| 10 | The product seen has no code, only a page address | Matching by address links 72% of product page views and 67% of sales [17] | Linked by page title first, plus five evident renames: 96% of views and 85% of sales |
| 11 | The country is scrambled | US ground delivery is chosen in 91% to 97% of purchases "from" every country, India included; browser languages are the same everywhere [18] | Country is not used |
| 12 | The device shows no relation with behaviour | Every step is within two points between desktop and mobile, which is unusual for a shop | No conclusion is drawn from it. It may be scrambled too |
| 13 | "Add to cart" carries the list of the page, not the product chosen | 91% of the events have exactly 12 products [19] | It counts as "a cart was used"; there are no carts by product |
| 14 | The channel does not match other traces of the origin | The mark of an ad click is in 25% of paid search visits, and also in 23% of organic and 21% of direct ones [20] | Channels are not compared. Question 2 cannot be answered |
| 15 | Orders of the last six days lost the names of their products | 26 to 31 January: 50 of 282 purchases name a product, and none on the 31st [21] | The product analysis ends on 25 January. Counting those visits made every product look worse |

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
refined by following the visitor over the next days: done in `docs/findings.md`, and 8% do order within 14 days.

The models count 13 sessions fewer in total (2 fewer with a cart), because a session that began before midnight on 25 November is left out.
