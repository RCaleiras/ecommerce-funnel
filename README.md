# Where does an online shop lose sales, and what is each fix worth?

**Status:** data quality checked and assumptions table built (2026-12-30). Models, analysis and dashboard not started.

> Data: a Google Analytics 4 sample from the Google Merchandise Store, **obfuscated by Google**, 2020-11-01 to 2021-01-31.
> Google warns that it holds placeholder values and that its internal consistency is limited. Costs and margins are not in
> it: where this project uses them, they are assumptions and are labelled as such.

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
- `warehouse/`: the dbt project. For now it holds the assumptions table and its tests.

Run a profiling query (Git Bash; each reads less than 3 GB):
`bq query --project_id=<your project> --use_legacy_sql=false --location=US --maximum_bytes_billed=3000000000 < sql/profiling/01_coverage.sql`

Build and test the dbt project (Git Bash, Python 3.12, a BigQuery dataset `ecommerce_dev` in the US region):
```bash
python -m venv .venv && .venv/Scripts/pip install -r requirements.txt
gcloud auth application-default login
export ECOMMERCE_GCP_PROJECT=<your project>
cd warehouse && ../.venv/Scripts/dbt build
```
