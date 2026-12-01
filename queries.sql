-- Supply Chain & Inventory Analysis: SQL queries (MySQL 8)
-- Table: supply_chain (imported from supply_chain_data.csv, 100 rows)

USE inventory;

-- Query 1: reorder point, days of cover and status per SKU
WITH m AS (
  SELECT SKU, `Product type` AS product_type, `Stock levels` AS stock,
         `Lead times` AS lead_time, `Supplier name` AS supplier,
         `Revenue generated` AS revenue,
         `Number of products sold` / 90.0 AS daily_demand
  FROM supply_chain
),
r AS (
  SELECT *,
         daily_demand * lead_time + 1.65 * daily_demand * 0.30 * SQRT(lead_time) AS reorder_point,
         stock / NULLIF(daily_demand, 0) AS days_of_cover
  FROM m
)
SELECT SKU, product_type, supplier, stock,
       ROUND(reorder_point, 1) AS reorder_point,
       ROUND(days_of_cover, 1) AS days_of_cover,
       CASE WHEN stock <= reorder_point THEN 'REORDER NOW'
            WHEN days_of_cover > 60 THEN 'OVERSTOCK'
            ELSE 'HEALTHY' END AS status
FROM r
ORDER BY days_of_cover;

-- Query 2: count of SKUs per status (expected: REORDER NOW 68, HEALTHY 27, OVERSTOCK 5)
WITH m AS (
  SELECT `Stock levels` AS stock, `Lead times` AS lead_time,
         `Number of products sold` / 90.0 AS daily_demand
  FROM supply_chain
),
r AS (
  SELECT *,
         daily_demand * lead_time + 1.65 * daily_demand * 0.30 * SQRT(lead_time) AS reorder_point,
         stock / NULLIF(daily_demand, 0) AS days_of_cover
  FROM m
)
SELECT CASE WHEN stock <= reorder_point THEN 'REORDER NOW'
            WHEN days_of_cover > 60 THEN 'OVERSTOCK'
            ELSE 'HEALTHY' END AS status,
       COUNT(*) AS skus
FROM r
GROUP BY status;

-- Query 3: supplier scorecard
SELECT `Supplier name` AS supplier,
       COUNT(*) AS skus,
       ROUND(SUM(`Revenue generated`), 0) AS revenue,
       ROUND(AVG(`Lead times`), 1) AS avg_lead_time,
       ROUND(AVG(`Defect rates`), 2) AS avg_defect_rate,
       ROUND(100 * AVG(CASE WHEN `Inspection results` = 'Fail' THEN 1 ELSE 0 END), 0) AS fail_pct
FROM supply_chain
GROUP BY `Supplier name`
ORDER BY revenue DESC;
