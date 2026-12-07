# Last-Mile Delivery Failure & Financial Exposure Analytics

**End-to-end e-commerce logistics analysis using Python, MySQL and Power BI**

This project analyses historical delivery outcomes in the **Olist Brazilian E-Commerce Public Dataset**. It measures delivery reliability, compares performance across customer states and shipping routes, examines recorded freight charges, and evaluates *illustrative* delay-expense scenarios. The project includes an analytical Python notebook, SQL reporting views, a four-page Power BI dashboard and a business insights report.

> **Financial interpretation:** Recorded freight charges are transaction values, **not actual carrier costs or profit**. All operating-cost, delay-expense and potential-savings estimates are based on analyst-defined assumptions; they do not represent measured losses, verified savings or guaranteed improvements. The primary analysis is limited to completed deliveries, not failed delivery attempts.

## Project overview

| Item | Description |
| --- | --- |
| Industry | E-commerce logistics / last-mile delivery |
| Source | Olist Brazilian E-Commerce Public Dataset (historical 2016–2018 orders) |
| Technologies | Python, Pandas, NumPy, Matplotlib, Jupyter, MySQL 8.0+, Power BI, DAX |
| Analytical unit | One completed order |
| Deliverables | Python notebook, MySQL reporting views, four-page dashboard, business report |

### Business questions

- How reliably do completed orders arrive by their estimated delivery dates?
- Which states have high absolute late-delivery volumes versus high late-delivery rates?
- How do same-state-only and interstate-involved orders differ in freight charges and delivery outcomes?
- Which regions rank highest under operational and financial-priority scoring?
- How do hypothetical delay-cost assumptions change simulated operating expenses and possible savings?

## Selected findings

The following values are the **historical baseline from the project's analysis**, with filters cleared:

| Metric | Result |
| --- | ---: |
| Completed deliveries | **96,470** |
| Late deliveries | **6,534** |
| Late-delivery rate | **6.77%** |
| Average delivery duration | **12.56 days** |
| Recorded freight charges | **R$2,198,145.90** |
| Modelled delay-related expense | **R$90,814.50** |

- **São Paulo (SP)** had the highest absolute late-delivery count: **1,820**.
- **Rio de Janeiro (RJ)** had **1,495** late orders and approximately **658.52 excess late orders** relative to the overall benchmark.
- **Alagoas (AL)** had the highest late-delivery rate (**21.41%**) among states meeting the **300-order** eligibility threshold.
- Average recorded freight was **R$26.94** for interstate-involved orders versus **R$15.35** for same-state-only orders. This is an association, not evidence that the route type caused the difference.

Full interpretations, recommendations and caveats: [Business Insights & Recommendations Report](reports/Last_Mile_Delivery_Business_Insights_and_Recommendations.pdf).

## Power BI dashboard

The report contains four pages. Each screenshot below links to the PNG in this repository (add your actual screenshots using the filenames shown).

### 1. Executive Overview

Delivery volumes, late-delivery KPIs, freight charges, monthly performance, and estimated delay expenses.

![Executive Overview dashboard](images/executive_overview.png)

### 2. Regional Performance

Eligible-state performance, late rates, excess late deliveries, and delivery-volume comparisons.

![Regional Performance dashboard](images/regional_performance.png)

### 3. Freight & Risk Analysis

Freight and delivery comparisons by route type, operational risk ranking, and financial-priority comparisons.

![Freight and Risk Analysis dashboard](images/freight_risk_analysis.png)

### 4. Decision Simulator

Interactive cost assumptions for daily delay expense, interstate surcharge and a hypothetical delay-expense reduction target.

![Decision Simulator dashboard](images/decision_simulator.png)

Open the interactive report in Power BI Desktop using [`powerbi/Last_Mile_Delivery_Analytics_Final.pbix`](powerbi/Last_Mile_Delivery_Analytics_Final.pbix). Slicers and parameters require Power BI; the PNGs are static previews.

## Project structure

```text
Last_Mile_Delivery_Analytics/
├── data/
│   ├── raw/                 # Original Olist CSVs (download locally; excluded from Git)
│   └── processed/           # Notebook-generated CSVs (excluded from Git)
├── notebooks/
│   └── Last_Mile_Delivery_Analytics.ipynb
├── sql/
│   ├── 01_database_setup.sql
│   ├── 02_data_validation.sql
│   ├── 03_delivery_analytics.sql
│   ├── 04_performance_views.sql
│   ├── 05_risk_analysis.sql
│   ├── 06_executive_summary.sql
│   └── README_SQL.md
├── powerbi/
│   └── Last_Mile_Delivery_Analytics_Final.pbix
├── images/
│   ├── executive_overview.png
│   ├── regional_performance.png
│   ├── freight_risk_analysis.png
│   └── decision_simulator.png
├── reports/
│   └── Last_Mile_Delivery_Business_Insights_and_Recommendations.pdf
├── README.md
├── requirements.txt
└── .gitignore
```

## Reproduce the Python analysis

**Prerequisites:** Python 3.11 (recommended) and the four original Olist CSV files listed below. The notebook uses local file paths relative to the project; no database is required for its main analysis.

1. Download the historical dataset from [Olist on Kaggle](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce). Follow its licence and usage conditions; the raw data is not included in this repository.
2. Place these files in `data/raw/` (or `data/`):
   - `olist_orders_dataset.csv`
   - `olist_customers_dataset.csv`
   - `olist_order_items_dataset.csv`
   - `olist_sellers_dataset.csv`
3. Create and activate a Python environment, then install dependencies:

   ```bash
   python -m pip install -r requirements.txt
   ```
4. Launch Jupyter:

   ```bash
   jupyter notebook
   ```
5. Open `notebooks/Last_Mile_Delivery_Analytics.ipynb`, select the environment kernel, and run **Restart & Run All**.
6. Inspect the generated outputs in `data/processed/`.

The notebook locates required CSV files by checking the current working directory and its ancestors for `data/raw/` and `data/`. Run Jupyter from the repository root or from its `notebooks/` subfolder.

**Execution status:** The supplied notebook has been structurally and syntactically reviewed, but a complete end-to-end run against the original CSV files still needs confirmation on a local machine. Verify outputs before publishing results as independently reproduced.

## Reproduce the SQL analysis

**Prerequisites:** MySQL 8.0+ and the same four Olist source datasets.

1. Open `sql/01_database_setup.sql` in MySQL Workbench and run it to create the schema and source tables.
2. Import the original customers, sellers, orders and order-item CSV data, respecting the foreign-key dependencies. The numbered SQL files **do not import the raw CSVs automatically**.
3. Run `sql/02_data_validation.sql` and check table row counts.
4. Run `sql/03_delivery_analytics.sql`, then `sql/04_performance_views.sql`, `sql/05_risk_analysis.sql` and `sql/06_executive_summary.sql` in that order.
5. Review `sql/README_SQL.md` for assumptions and cautions before modifying an existing database.

**Caution:** `CREATE OR REPLACE VIEW` replaces matching existing view definitions. Use a test database or back up any existing views before rerunning these scripts against a database connected to Power BI. The organised SQL package has **not** been independently runtime-tested against the populated database.

## Methodology and assumptions

**Delivery definition:** An order must have `order_status = 'delivered'` and a recorded delivery timestamp. An order is late when the *calendar date* of actual delivery exceeds the estimated delivery date.

**Route definition:** "Interstate involved" means at least one order item has a seller state different from the customer state; "Same-state only" means all known seller states match the customer state. Missing route information may be labelled "Unknown".

**Modelled cost components:**

| Parameter | Baseline |
| --- | ---: |
| Base operating cost per order | R$5.00 |
| Additional interstate-involved cost per order | R$4.00 |
| Cost per chargeable delay day | R$1.50 |
| Maximum chargeable delay days per order | 30 |

Modelled operating cost per order = `5 + (4 × interstate_flag) + (1.5 × chargeable_delay_days)`.

A **20% hypothetical reduction in the delay-related component** yields **R$18,162.90** in modelled savings at baseline. This is a scenario calculation, not a prediction or a verified improvement.

**State risk scores:** Both scores use min–max normalised historical state metrics. The operational score weights late rate **35%**, estimated delay expense per order **40%** and total estimated delay expense **25%**. The financial-priority score uses **25%**, **25%** and **50%**, respectively. State ranks are compared for states with at least **300 completed orders**.

## Limitations

- These are historical 2016–2018 deliveries and cannot describe current operations.
- Analysis of completed orders is **not** a measurement of failed delivery attempts.
- Freight charges are not operating expenses or accounting profit.
- Cost and savings estimates are illustrative and omit implementation costs.
- State and route comparisons are descriptive; they do not prove the causes of delivery delays.
- Risk rankings depend on analyst-selected weights and the sample-size threshold.

## Data source and attribution

**Olist Brazilian E-Commerce Public Dataset**, available on [Kaggle](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce). Check the dataset listing and licence before redistribution. Raw CSVs are excluded by default.

## Project status

Power BI dashboards and the business report have been prepared. **Local notebook execution, database view recreation and final GitHub publication checks remain to be completed** before the repository can be described as fully reproducible.
