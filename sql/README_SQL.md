# Last-Mile Delivery Analytics — SQL

MySQL 8.0+ SQL scripts extracted and organized from the project's original SQL work.

## Run order

1. `01_database_setup.sql` — creates the schema and four raw tables if absent.
2. **Import the original Olist customers, orders, sellers and order_items CSV data into those tables** (not supplied by these scripts). Observe foreign-key order: customers and sellers before orders and order_items; orders before order_items.
3. `02_data_validation.sql` — checks imported row counts and basic completeness.
4. `03_delivery_analytics.sql` — creates `vw_delivery_analytics` (order-grain reporting view).
5. `04_performance_views.sql` — creates `vw_state_performance`, `vw_monthly_performance`, `vw_route_performance`.
6. `05_risk_analysis.sql` — creates `vw_risk_scores`.
7. `06_executive_summary.sql` — creates `vw_executive_summary` and checks counts across views.

The `exploratory_queries_original.sql` file retains the original exploratory SQL for reference; **do not run the full file on a populated database**, because it also includes schema creation and repeated analysis commands.

## Analytical assumptions

- A completed delivery is an order with status `delivered` and recorded actual and estimated customer delivery dates.
- Late status compares the **calendar date** of delivery against the estimated delivery date.
- Route classification is made at order level; `Interstate involved` means at least one item has a seller in another state.
- Hypothetical costs: R$5 per order, R$4 extra for an interstate-involved order, R$1.50 per chargeable late day (capped at 30 days). These are not actual financial losses.
- Operational risk weights: late rate 35%, delay cost/order 40%, total delay cost 25%. Financial priority weights: 25%, 25%, 50%. Min-max score scaling is across all observed states; rankings apply to states with at least 300 orders.
- `CREATE OR REPLACE VIEW` will replace an existing view of the same name. Before doing this in a live Power BI-connected database, back up and verify that view definitions match.

## Validation status

Extracted from the uploaded source SQL and checked for complete view definitions and dependency order. These scripts have **not** been executed against the user's MySQL database, so full runtime and KPI parity validation remain pending.
