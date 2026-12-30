# Assumptions (sources checked on 2026-12-30)

The Google data has sales but no costs. These values fill the gap so that a lost sale can be priced. **None is a figure of the
Google Merchandise Store**: they are public benchmarks, and any result that uses them is labelled "assumption" and shown as a range.

The table is `warehouse/seeds/assumptions.csv`, with the source link of every value. The Google events are never changed.

| Assumption | Applies to | Low | Central | High | Source |
|---|---|---|---|---|---|
| Gross margin | Apparel | 33.4% | 42.5% | 49.8% | ASI; Damodaran |
| Gross margin | Other products | 28.2% | 33.4% | 42.5% | Damodaran; ASI |
| Paid search, cost per click | All | USD 0.40 | USD 0.69 | USD 1.16 | WordStream |
| Shipping, per order | United States | USD 5.04 | USD 7.64 | USD 13.20 | USPS rates, via Stamps.com |
| Shipping, per order | International | USD 19.71 | USD 22.33 | USD 42.28 | USPS rates, via Stamps.com |
| Payment fee, share of the sale | United States | 2.9% | 2.9% | 2.9% | Stripe |
| Payment fee, share of the sale | International | 3.9% | 3.9% | 4.9% | Stripe |
| Payment fee, fixed per order | All | USD 0.30 | USD 0.30 | USD 0.30 | Stripe |
| Returns, share of sales | All | 10.6% | 18.1% | 20.8% | NRF and Appriss Retail |

Low and high describe the size of the number, not a bad or a good case. A pessimistic case takes the **low** margin and the **high** costs.

## Limits
- **Who pays for shipping is unknown.** The data has no shipping amounts. If the customer pays, the cost to the shop is zero. Results
  must be shown both ways.
- **The international rows are not used in the results.** Only 44 of the 3,922 orders with a delivery method chose international shipping, and
  the country in the data is scrambled (`docs/data_quality.md`, problem 11). They stay in the table for reference.
- **Parcel weight is unknown.** The range goes from a parcel under 1 lb to a medium box. The low and central US values are for the
  nearest zone, so distant customers cost more.
- **Cost per click is older than the data** (2017 to 2019), and the high value is for text ads, not shopping ads.
- **Margins are averages of listed companies or of an industry**, and 2020 was unusual. The shop sells its own brand, so its real
  margin may be above the range.
- **The payment fee is a list price.** A large shop would negotiate a lower one.
- **The 18.1% return rate is our division** of two published totals (USD 102 bn returned, USD 565 bn sold online).
- **What a return costs to handle is not covered**, only the sale that is undone.
- Gift cards earn no margin when sold. They are 1% of the sales, too little to matter, so they were not taken out.
