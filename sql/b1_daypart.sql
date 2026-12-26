-- B1 Daypart and Cluster: compliance by daypart and cluster
SELECT CASE WHEN CAST(strftime('%H', order_ts) AS INTEGER) BETWEEN 7 AND 10 THEN 'Morning'
  WHEN CAST(strftime('%H', order_ts) AS INTEGER) BETWEEN 11 AND 14 THEN 'Midday'
  WHEN CAST(strftime('%H', order_ts) AS INTEGER) BETWEEN 15 AND 18 THEN 'Afternoon'
  WHEN CAST(strftime('%H', order_ts) AS INTEGER) BETWEEN 19 AND 21 THEN 'Evening'
  ELSE 'Night' END AS daypart, COUNT(*) AS delivered,
  ROUND(100.0 * SUM(delivery_minutes <= 10) / COUNT(*), 2) AS compliance_pct
FROM orders_clean WHERE status = 'delivered' GROUP BY daypart;
SELECT city, cluster, COUNT(*) AS delivered,
  ROUND(100.0 * SUM(delivery_minutes <= 10) / COUNT(*), 2) AS compliance_pct
FROM orders_clean WHERE status = 'delivered' GROUP BY city, cluster ORDER BY compliance_pct;
