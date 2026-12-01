CREATE DATABASE inventory
USE inventory;
SELECT COUNT(*) FROM supply_chain_data;      -- must return 100
SELECT * FROM supply_chain_data LIMIT 5;     -- look at the first rows
WITH m AS (
  SELECT `Stock levels` AS stock, `Lead times` AS lead_time,
         `Number of products sold` / 90.0 AS daily_demand
  FROM supply_chain_data
),
r AS (
  SELECT *, daily_demand * lead_time + 1.65 * daily_demand * 0.30 * SQRT(lead_time) AS reorder_point,
         stock / NULLIF(daily_demand, 0) AS days_of_cover
  FROM m
)
SELECT CASE WHEN stock <= reorder_point THEN 'REORDER NOW'
            WHEN days_of_cover > 60 THEN 'OVERSTOCK' ELSE 'HEALTHY' END AS status,
       COUNT(*) AS skus
FROM r
GROUP BY status;

USE inventory;

SELECT `Supplier name` AS supplier,
       COUNT(*) AS skus,
       ROUND(SUM(`Revenue generated`), 0) AS revenue,
       ROUND(AVG(`Lead times`), 1) AS avg_lead_time,
       ROUND(AVG(`Defect rates`), 2) AS avg_defect_rate,
       ROUND(100 * AVG(CASE WHEN `Inspection results` = 'Fail' THEN 1 ELSE 0 END), 0) AS fail_pct
FROM supply_chain_data
GROUP BY `Supplier name`
ORDER BY revenue DESC;
