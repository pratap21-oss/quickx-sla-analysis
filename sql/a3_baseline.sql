-- A3 Baseline Compliance: overall, by city, by week
SELECT COUNT(*) AS delivered,
  ROUND(100.0 * SUM(delivery_minutes <= 10) / COUNT(*), 2) AS compliance_pct
FROM orders_clean WHERE status = 'delivered';
SELECT city, COUNT(*) AS delivered,
  ROUND(100.0 * SUM(delivery_minutes <= 10) / COUNT(*), 2) AS compliance_pct
FROM orders_clean WHERE status = 'delivered' GROUP BY city;
SELECT CAST((julianday(order_ts) - julianday('2026-11-02')) / 7 AS INTEGER) + 1 AS week_no,
  COUNT(*) AS delivered,
  ROUND(100.0 * SUM(delivery_minutes <= 10) / COUNT(*), 2) AS compliance_pct
FROM orders_clean WHERE status = 'delivered' GROUP BY week_no ORDER BY week_no;
