# Findings (2026-12-30)

Google Merchandise Store sample, obfuscated by Google. Funnel figures cover the 67 days from 2020-11-26 to 2021-01-31, which include
Christmas. Money figures marked **assumption** use public benchmarks, not shop figures (`docs/assumptions.md`).

## 1. Where are most sales lost, and for whom?
**At the cart: 61% of the visits with a cart never reach the checkout.** Few of them come back: 8% order in the next 14 days.

| Stopped after | Visits lost | Share of the step | Ordered within 14 days anyway |
|---|---|---|---|
| Cart | 8,906 | 61% | 8% |
| Checkout | 2,482 | 33% | 4% |
| Payment details | 1,327 | 27% | 21% |

The last column covers the visits with 14 days of data after them.

**First visits are lost at the checkout.** 48% of them stop there, against 18% of returning visits, and only 2% order in the next 14
days. They are 73% of all the visits lost at that step. Returning visitors also buy five times as often (3.29% of visits against 0.67%).
Part of the gap is that people who return already want to buy, so it shows where to look, not what the cause is.

Device and country give no answer: see problems 11 and 12 in `docs/data_quality.md`.

## 2. Which channels bring buyers?
**This data cannot tell.** The channels look different at first (paid search 0.98%, other sites 1.33%), but the gap is only the share
of returning visitors in each one. Among first visits they all buy at 0.62% to 0.72%, apart from one group of 633 visits. The label also
disagrees with the trace an ad click leaves (problem 14). Ranking channels here would be inventing a result.

## 3. Which products are seen a lot and bought little?
Linking pages to sales by title raised the coverage from 72% to 96% of page views, and from 67% to 85% of sales. This part ends on
25 January, because later orders lost the names of their products (problem 15).

- **Some popular pages stopped selling.** The black Google leather strap hat had 888 visits in the period and no sale after 24 November,
  after 38 orders that month. The blue one had 357 visits after its last sale on 9 December. The likely reason is that they were out of
  stock, which the shop can check. At the typical rate (5.3 orders per 100 visits) the black hat alone would have had about 47 orders.
- **Others sell, but at about half the typical rate:** Google Chrome Dinosaur Collectible (1,519 visits, 2.9 orders per 100),
  Google Land & Sea French Terry Sweatshirt (877, 2.9) and Google Infant Charcoal Onesie (826, 2.3).

An order counts wherever the buyer saw the product, so the rate compares products; it is not a conversion rate.

## 4. What is each fix worth? (assumption)
The yardstick is the same for the three steps: losing 1 visitor in 10 fewer. It is not a forecast. Values are for the 67 days.
This table counts people and not visits, because someone who leaves three carts is one lost customer (7,812 people left the 8,906 carts).

| Fix | Extra orders | Extra sales | Extra profit, central | Extra profit, full range |
|---|---|---|---|---|
| Cart | 352 | USD 24,300 | USD 4,300 to 7,000 | USD 600 to 9,400 |
| Checkout | 170 | USD 11,700 | USD 2,100 to 3,400 | USD 300 to 4,500 |
| Payment details | 94 | USD 6,500 | USD 1,100 to 1,900 | USD 200 to 2,500 |

The central range goes from "the shop pays for shipping" to "the customer pays".

- **No cost assumption changes the order of the fixes**, because the profit per order is the same in the three. What can change it is the
  cost of each fix and how much it really achieves.
- **The shop should first find out who pays for shipping and its real margin.** An average order (USD 69) leaves USD 12 if the shop pays
  for shipping and USD 20 if the customer does. The margin alone moves it between USD 8 and 17.
- **Buying clicks to bring new visitors loses money in every scenario.** A new visitor brings 1.4 orders per 100 in 14 days, worth USD 0.02
  to 0.38 per click, and the lowest benchmark is USD 0.40. This counts only the first 14 days and assumes ad visitors behave like any
  other new visitor.

## 5. How would the shop test the best fix?
An A/B test on the cart, split by visitor, measuring who orders within 14 days of the first cart (21.4% today). About 179 new visitors
reach the cart each day.

| Increase to detect in the visitors who order | Visitors per group | Days to fill, plus 14 to follow up |
|---|---|---|
| 5% | 23,471 | 262 |
| 10% | 5,967 | 67 |
| 15% | 2,695 | 31 |
| 20% | 1,539 | 18 |

The cart fix in question 4 would be an increase of about 14%, so the test takes about seven weeks. A fix expected to bring 5% is not worth
testing at this traffic. (5% significance, 80% power; `sql/analysis/01_test_size.sql`.)

## Recommendation
1. Check the stock of the popular products that stopped selling. It costs almost nothing.
2. Test a cart fix first: it has the most to win under every assumption.
3. Then look at the checkout for first visits, for example whether they are made to create an account or see the shipping cost too late.
   These are ideas to check: the data does not show the reason.
4. Before paying for clicks, find out the real margin and who pays for shipping.
