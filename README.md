# Supply Chain & Inventory Analysis

**68 of 100 products need reordering now, putting 69% of revenue at stock-out risk.** This project finds which SKUs must be reordered, which are overstocked, and which suppliers create the most risk, using Python, SQL and (optionally) Power BI.

![Stock cover vs lead time](chart_cover_vs_leadtime.png)

## Business questions
1. Which SKUs are at stock-out risk (stock at or below the reorder point)?
2. How many days of stock does each SKU have compared with its supplier lead time?
3. Which SKUs are overstocked and tying up cash?
4. Which suppliers and carriers are slowest, costliest or lowest quality?

## Dataset
Kaggle **Supply Chain Analysis** (`supply_chain_data.csv`): 100 SKUs × 24 columns covering product type, price, units sold, revenue, stock levels, lead times, order quantities, shipping carriers and costs, suppliers, manufacturing costs, inspection results and defect rates. No missing values or duplicate SKUs.

## Tools
Python (pandas, NumPy, Matplotlib) in Google Colab · SQL (MySQL 8, plus SQLite inside the notebook for validation)

## Method
| Metric | Formula |
|---|---|
| Daily demand | Units sold ÷ 90 days (assumption: the dataset has no dates) |
| Safety stock | 1.65 × daily demand × 0.30 × √lead time (95% service level, 30% demand variability) |
| Reorder point | Daily demand × lead time + safety stock |
| Days of cover | Stock level ÷ daily demand |
| Status | **REORDER NOW** if stock ≤ reorder point · **OVERSTOCK** if cover > 60 days · otherwise **HEALTHY** |

## Key findings
- **68 SKUs need reordering now**; they generate **$396,946 of $577,605 revenue (69%)**.
- **Skincare is most at risk:** 32 of 40 skincare SKUs need reordering (vs 24 of 34 haircare, 12 of 26 cosmetics).
- Only **5 SKUs are overstocked**; 27 are healthy.
- **Supplier 1** has the most reorder-now SKUs (20) but the **lowest defect rate (1.80%)**.
- **Supplier 4** has the longest average lead time (17.0 days) and **67% of its SKUs failed inspection**.
- **Carrier B** is the fastest (5.3 days) at about the same cost as Carriers A and C.

### Supplier scorecard
| Supplier | SKUs | Revenue ($) | Avg lead time (days) | Avg defect rate (%) | Inspection fail (%) | Reorder now |
|---|---|---|---|---|---|---|
| Supplier 1 | 27 | 157,529 | 16.8 | 1.80 | 22 | 20 |
| Supplier 2 | 22 | 125,467 | 16.2 | 2.36 | 36 | 15 |
| Supplier 5 | 18 | 110,343 | 14.7 | 2.67 | 39 | 9 |
| Supplier 3 | 15 | 97,796 | 14.3 | 2.47 | 20 | 14 |
| Supplier 4 | 18 | 86,469 | 17.0 | 2.34 | 67 | 10 |

### Sensitivity check
The sales period is an assumption, so the analysis was repeated for four periods:

| Assumed sales period | Reorder now | Healthy | Overstock |
|---|---|---|---|
| 30 days | 83 | 16 | 1 |
| **90 days (used)** | **68** | **27** | **5** |
| 180 days | 44 | 42 | 14 |
| 365 days | 26 | 39 | 35 |

For any period up to six months, more SKUs need reordering than are healthy, so low stock relative to demand is a robust finding.

## Charts
**Stock level vs reorder point (simulated for one SKU):** stock falls with daily demand, an order is placed at the reorder point and arrives after the lead time.

![Stock level vs reorder point](chart_stock_vs_reorder.png)

## Recommendations
1. Reorder REORDER NOW SKUs this week, starting with skincare and the highest-revenue SKUs.
2. Pause purchasing for the 5 overstocked SKUs until cover falls below 60 days.
3. Agree faster replenishment with Supplier 1 (most at-risk SKUs, best quality).
4. Run a quality review with Supplier 4 (67% inspection failures, longest lead time) and Supplier 5 (highest defect rate).
5. Shift more shipments to Carrier B, which is fastest at the same cost.

## Validation
The SKU status counts were reproduced in SQL (SQLite in the notebook and MySQL in `queries.sql`) and match the Python results exactly: 68 / 27 / 5.

## Repository structure
```
├── supply_chain_data.csv          # raw dataset (Kaggle)
├── inventory_analysis.ipynb       # full analysis notebook (Python + SQL validation)
├── queries.sql                    # MySQL queries: SKU status, status counts, supplier scorecard
├── inventory_status.csv           # output: every SKU with reorder point, days of cover, status
├── supplier_summary.csv           # output: supplier scorecard
├── chart_stock_vs_reorder.png
├── chart_cover_vs_leadtime.png
├── requirements.txt
└── README.md
```

## How to run
**Google Colab:** open `inventory_analysis.ipynb` in Colab, upload `supply_chain_data.csv` when prompted, then **Runtime → Run all**.

**Locally:**
```bash
pip install -r requirements.txt
jupyter notebook inventory_analysis.ipynb
```

## Limitations
- The dataset is a single snapshot with no dates, so daily demand uses an assumed 90-day sales period (tested above).
- Demand variability (30%) and service level (95%) are assumptions; real daily sales history would let them be measured.
- The stock-vs-reorder-point chart is a simulation for one SKU, not real daily data.

## Next steps
- Add a Power BI dashboard (KPI cards, SKU status table, supplier comparison).
- With daily sales data: forecast demand and measure real supplier delivery times.

---
**Author:** Pradeep Amileneni · [LinkedIn](https://linkedin.com/in/amileneni-pradeep) · [GitHub](https://github.com/Pradeep0713)
