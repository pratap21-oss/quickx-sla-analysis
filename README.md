# QuickX SLA Analysis — 10-Minute Delivery Promise

## Question
Is QuickX actually delivering in 10 minutes, or just promising it? Where and when does the promise break?

## Data
- orders_raw.csv (not in repo — generated locally, 200k rows, Nov-Dec 2026)
- dark_stores.csv — store_id → city, cluster
- Generated with make_data.py (seeded, reproducible)

## How to run
python make_data.py
python clean.py
python pipeline.py
python analysis.py

## Cleaning (clean.py)
- Dropped exact duplicate rows
- Removed test account test_01
- Dropped source city column (unreliable), re-joined from dark_stores.csv on store_id (many_to_one validated)

## Method
- Compliance = % of delivered orders with delivery_minutes <= 10
- Slices: city, week, daypart, cluster, category, city x category
- Excess-late = observed late orders minus expected late at overall late rate
- 95% CIs on mean delivery-minute gaps for the three main claims

## Findings
- Overall compliance ~66% — promise fails 1 in 3 delivered orders
- Bengaluru ~59%, Mumbai ~69%, Delhi ~70%
- Evening (19-21h) worst daypart, ~55-58%
- Whitefield (Bengaluru) worst cluster, ~54%
- Mumbai Fruits & Vegetables worst city x category, ~52%
- Ice Cream & Frozen looks bad overall but gap disappears outside Evening — it is an Evening problem, not a category problem

## What I would do next
- Evening surge staffing / batching in Whitefield first
- Separate audit of Mumbai F&V picking/packing
- Re-check after 2 weeks with same pipeline — do not change definitions mid-way

## Files
- clean.py — cleaning
- pipeline.py — clean + check + summarize
- analysis.py — full slice + CI analysis
- sql/a3_baseline.sql — overall / city / weekly compliance
- sql/b1_daypart.sql — daypart + cluster
- sql/b2_category.sql — category + city x category
- sql/b3_excess.sql — excess-late by daypart
