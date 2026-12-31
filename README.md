# Where does an online shop lose sales, and what is each fix worth?

**[Watch the 84-second video](https://rcaleiras.github.io/ecommerce-funnel/video/)** · [Dashboard](#dashboard) · [Findings](docs/findings.md)

**Status:** data quality, dbt models and analysis done (2026-12-30). Power BI dashboard built and checked.

## Main results
- **Most sales are lost at the cart:** 61% of the visits with a cart never reach the checkout, and only 8% of them order in the next 14 days.
- **First visits are lost at the checkout:** 48% stop there, against 18% of returning visits.
- **Popular pages stopped selling:** one hat had 888 visits after its last sale, probably because it was out of stock.
- **The cart is the first thing to fix under every cost assumption**, and an A/B test of it would take about seven weeks.
- **Channels, countries and devices are not compared:** checks showed that the obfuscation makes those labels unreliable.

Details and limits: `docs/findings.md`.

> Data: a Google Analytics 4 sample from the Google Merchandise Store, **obfuscated by Google**, 2020-11-01 to 2021-01-31.
> Google warns that it holds placeholder values and that its internal consistency is limited. Costs and margins are not in
> it: where this project uses them, they are assumptions and are labelled as such.

## The project in one minute
[![Projected light on a white model of a shop: 100 trolleys move down a funnel and 25 reach the end, while the ones that stop turn orange](docs/images/video.jpg)](https://rcaleiras.github.io/ecommerce-funnel/video/)

84 seconds, with music and all the text on screen. [Credits](docs/video/CREDITS.md)

## Business questions
1. At which step between seeing a product and paying are most sales lost, and for whom?
2. Which channels bring buyers, and which only bring visits?
3. Which products are seen a lot and bought little?
4. With the assumed margins and costs, what is each fix worth, and which assumption would change the decision?
5. How would the shop test the best fix before paying for it?

## Rules
- The original events are never changed, extended or copied. They are queried in place.
- Assumptions live in their own table, each with a source and a low, central and high value.
- Only aggregated results are published. Google is credited; no licence is stated for the data itself.

## Where things are
- `docs/data_quality.md`: what is wrong with the data and what we do about it.
- `sql/profiling/`: the queries behind it, numbered. Read only.
- `docs/assumptions.md`: the margins and costs we assume, their sources and their limits.
- `docs/findings.md`: the answers to the five questions.
- `dashboard/`: the Power BI project and the aggregated data it reads.
- `sql/dashboard/`: the queries that export that data.
- `sql/analysis/`: test size and sensitivity, run on the dbt tables.
- `warehouse/`: the dbt project (staging, facts and marts, with tests).

Run a profiling query (Git Bash; each reads less than 3 GB):
`bq query --project_id=<your project> --use_legacy_sql=false --location=US --maximum_bytes_billed=3000000000 < sql/profiling/01_coverage.sql`

Build and test the dbt project (Git Bash, Python 3.12, a BigQuery dataset `ecommerce_dev` in the US region):
```bash
python -m venv .venv && .venv/Scripts/pip install -r requirements.txt
gcloud auth application-default login
export ECOMMERCE_GCP_PROJECT=<your project>
cd warehouse && ../.venv/Scripts/dbt build
```

## Dashboard
![The dashboard, with its filters in use](docs/images/dashboard.gif)

Open `dashboard/online-shop-funnel.pbip` in Power BI Desktop and press "Refresh now". It needs no account and no settings: the
aggregated data is inside the project, copied from `dashboard/data/`.

| Page | Question it answers |
|---|---|
| Where sales are lost | At which step do visits stop, and who comes back? |
| Products | Which products are seen a lot and bought little, or stopped selling? |
| What a fix is worth | How much is each fix worth under each cost scenario, and how long would a test take? |
| About the data | What can this data not say? |

### Where sales are lost
![Funnel page: 61% of the visits with a cart never reach the checkout](docs/images/1-where-sales-are-lost.png)

### Products
![Products page: popular products that stopped selling](docs/images/2-products.png)

### What a fix is worth
![Fix value page: the cart is worth the most in the central scenario](docs/images/3-what-a-fix-is-worth.png)

To update the data, run each query in `sql/dashboard/`, plus `sql/analysis/01_test_size.sql`, save the results as CSV in
`dashboard/data/` and run `python dashboard/embed_data.py`.
