-- B3 Excess-Late: observed late minus expected late
WITH base AS (SELECT * FROM orders_clean WHERE status = 'delivered'),
overall AS (SELECT 1.0 * SUM(delivery_minutes > 10) / COUNT(*) AS late_rate FROM base)
SELECT CASE WHEN CAST(strftime('%H', order_ts) AS INTEGER) BETWEEN 7 AND 10 THEN 'Morning'
  WHEN CAST(strftime('%H', order_ts) AS INTEGER) BETWEEN 11 AND 14 THEN 'Midday'
  WHEN CAST(strftime('%H', order_ts) AS INTEGER) BETWEEN 15 AND 18 THEN 'Afternoon'
  WHEN CAST(strftime('%H', order_ts) AS INTEGER) BETWEEN 19 AND 21 THEN 'Evening'
  ELSE 'Night' END AS daypart, COUNT(*) AS orders,
  SUM(delivery_minutes > 10) AS late,
  ROUND(SUM(delivery_minutes > 10) - COUNT(*) * (SELECT late_rate FROM overall), 1) AS excess_late
FROM base GROUP BY daypart ORDER BY excess_late DESC;
