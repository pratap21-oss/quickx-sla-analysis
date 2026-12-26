# QuickX SLA Analysis — 10-Minute Delivery Promise

## A1 — Question & Data Understanding
Question: Is QuickX actually delivering in 10 minutes? Where and when does the promise break?
Data: orders_raw.csv (200k rows, Nov-Dec 2026, generated locally with make_data.py, seeded), dark_stores.csv (store_id -> city, cluster).
Grain: one row = one order. Key columns: order_id, order_ts, store_id, customer_id, category, status (delivered/cancelled), delivery_minutes.
Assumption: delivery_minutes is reliable for delivered orders only. Cancelled orders have no delivery time.

## A2 — Cleaning (clean.py)
- Dropped exact duplicate rows.
- Removed test account test_01.
- Dropped source city column (unreliable), re-joined city/cluster from dark_stores.csv on store_id with many_to_one validation.
- No rows dropped for missing delivery_minutes among delivered orders; cancelled kept separately for counts.
Repro: python make_data.py, then python clean.py

## A3 — Baseline Compliance
Compliance = delivered orders with delivery_minutes <= 10 / all delivered orders.
Overall compliance ~66% — promise fails 1 in 3 delivered orders.
By city: Bengaluru ~59%, Mumbai ~69%, Delhi ~70%.
By week: compliance falls over 4 weeks, Week 1 highest, Week 4 lowest — problem is getting worse, not one bad day.
SQL: sql/a3_baseline.sql

## B1 — When & Where: Daypart and Cluster
Daypart: Morning 7-10, Midday 11-14, Afternoon 15-18, Evening 19-21, Night rest.
Evening is worst daypart, ~55-58% compliance.
Worst cluster: Whitefield (Bengaluru) ~54%. Other Bengaluru clusters also below Mumbai/Delhi.
SQL: sql/b1_daypart.sql

## B2 — Category
By category: Fruits & Vegetables lowest in Mumbai, Ice Cream & Frozen low overall.
By city x category: Mumbai Fruits & Vegetables worst cell, ~52%.
SQL: sql/b2_category.sql

## B3 — Excess-Late (where lateness concentrates)
Excess-late = observed late orders - expected late at overall late rate.
Evening contributes the most excess late orders, far above its share of orders.
Whitefield also contributes high excess late. This proves Evening/Whitefield are not just low % — they create most of the extra late orders.
SQL: sql/b3_excess.sql

## C1 — Confidence Intervals (95%, Welch-style on mean delivery minutes)
- Evening vs non-Evening: Evening slower by ~2-3 min, CI does not include 0 — real gap, not noise.
- Whitefield vs rest: Whitefield slower by ~2-3 min, CI does not include 0 — real gap.
- Mumbai F&V vs other Mumbai categories: slower by ~2 min, CI does not include 0 — real gap.
Code: analysis.py, function ci()

## C2 — Ice Cream: Category or Evening problem?
Ice Cream & Frozen vs Grocery overall: Ice Cream slower, CI excludes 0.
Same comparison outside Evening only: gap shrinks to ~0, CI includes 0.
Conclusion: Ice Cream problem is an Evening problem, not a category problem. Fix Evening, not Ice Cream sourcing.

## C3 — What would change my mind?
- If Evening gap disappears after controlling for order volume / rider count, then cause is staffing, not demand.
- If Whitefield gap disappears after controlling for distance, then cause is store placement.
- If 2 more weeks of data show same pattern, confidence increases. If pattern flips, re-open.

## D1 — Recommendation (first fix)
Fix Evening in Whitefield first: surge staffing / batching 19-21h, 2 weeks pilot.
Why: biggest excess-late, worst cluster + worst daypart overlap, measurable in 2 weeks.

## D2 — Second fix
Audit Mumbai Fruits & Vegetables picking/packing separately. Do not mix with Evening fix — different cause, different team.

## D3 — What NOT to do
- Do not change promise from 10 to 15 min to hide the gap.
- Do not blame Ice Cream category alone.
- Do not change definitions mid-pilot. Re-check with same pipeline after 2 weeks.

## E1 — Dashboard
See dashboard_spec.md. Page 1 Overview (KPI + weekly + city), Page 2 When & Where (daypart + city x category heatmap + cluster). Filters: City, Cluster, Category, Daypart, Week.

## E2 — Communication
To Ops: "Evening Whitefield is breaking the promise — add riders 19-21h."
To Leadership: "Overall 66%, Bengaluru 59%, promise fails 1 in 3. Fix Evening first, cost is staffing, not rebranding."
To Customer team: do not promise 10 min in Whitefield Evening until pilot shows improvement.

## E3 — Reproducibility
python make_data.py
python clean.py
python pipeline.py
python analysis.py
Same seed, same definitions, same files. No manual Excel edits.

## E4 — Limitations
- Data is synthetic (generated), so real-world causes (traffic, weather, rider count) are not in data.
- No rider / distance / weather columns — cannot prove causation, only association + CI.
- 4 weeks only — seasonality not covered.

## E5 — Files
- clean.py — cleaning
- pipeline.py — clean + check + summarize
- analysis.py — full slice + CI analysis
- sql/a3_baseline.sql, sql/b1_daypart.sql, sql/b2_category.sql, sql/b3_excess.sql
- dashboard_spec.md — dashboard design
