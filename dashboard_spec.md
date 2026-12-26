# Dashboard Spec — QuickX SLA

## Audience
Ops manager — daily check: promise tut kahan raha hai, aaj kya fix karna hai.

## Page 1 — Overview
- KPI cards: Overall compliance %, Delivered orders, Cancelled orders, Avg delivery minutes
- Line chart: Compliance % by week (Week 1 to Week 4)
- Bar chart: Compliance % by city (Bengaluru, Mumbai, Delhi)
- Table: Worst 5 clusters by compliance

## Page 2 — When & Where it breaks
- Bar chart: Compliance % by daypart (Morning, Midday, Afternoon, Evening, Night)
- Heatmap: City x Category compliance %
- Bar chart: Compliance % by cluster, sorted worst to best

## Filters
- City, Cluster, Category, Daypart, Week

## Definitions
- Compliance = delivered orders with delivery_minutes <= 10 / all delivered orders
- Late = delivery_minutes > 10
- Excess-late = observed late - expected late at overall late rate

## Decisions this dashboard supports
- Evening surge staffing in Whitefield first
- Mumbai F&V picking/packing audit
- Do not change promise to 15 min without fixing Evening first
