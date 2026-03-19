# Customer Segmentation for CRM & Marketing

SQL-based customer segmentation project built on a BigQuery e-commerce dataset. Designed to support retention and growth campaigns.

## Tech stack
SQL (BigQuery)

## Segments built
| Segment | Logic |
|---|---|
| Dormant Clients | Purchased 6–18 months ago, no recent activity |
| Holiday High Spenders | Spent 500€+ during Nov–Dec campaign |
| Bulk Buyers | Orders with 10+ distinct products or 100+ units |
| One-Time Buyers | Exactly 1 order in the last 12 months |
| Cross-Border Buyers | Non-UK customers with 2+ orders in 12 months |

## Files
- `audiencia_1.sql` — Dormant Clients
- `audiencia_2.sql` — Holiday High Spenders
- `audiencia_3.sql` — Bulk Buyers
- `audiencia_4.sql` — One-Time Buyers
- `audiencia_5.sql` — Cross-Border Buyers

## Notes
Each query uses rolling time windows via CTEs and includes instructions for monthly automated execution.
