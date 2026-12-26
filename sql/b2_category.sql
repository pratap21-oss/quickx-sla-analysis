-- B2 Category: compliance by category and city x category
SELECT category, COUNT(*) AS delivered,
  ROUND(100.0 * SUM(delivery_minutes <= 10) / COUNT(*), 2) AS compliance_pct
FROM orders_clean WHERE status = 'delivered' GROUP BY category;
SELECT city, category, COUNT(*) AS delivered,
  ROUND(100.0 * SUM(delivery_minutes <= 10) / COUNT(*), 2) AS compliance_pct
FROM orders_clean WHERE status = 'delivered' GROUP BY city, category ORDER BY compliance_pct;
