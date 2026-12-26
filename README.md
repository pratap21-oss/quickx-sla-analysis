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
- ## E2 — Explainer for Dark-Store Manager 

Compliance 84% ka matlab hai: har 100 delivered orders me se 84 orders 10 minute ke andar pahunche, aur 16 orders late hue. Ye ek share hai, average nahi hai.

Average delivery time 8 minute hona is baat ka proof nahi hai ki promise poora ho raha hai. Average ek hi number me sab kuch chhupa deta hai. Example: agar 84 orders 6 minute me pahunche aur 16 orders 18 minute me pahunche, to average abhi bhi lagbhag 8 minute aayega, lekin 16 customer ko promise toota. Isliye average dekh kar khush hona galat hai, compliance dekhna sahi hai.

95% confidence interval ka matlab hai: agar hum aisi hi 100 baar alag-alag order samples lein, to lagbhag 95 baar asli compliance isi range ke andar hoga. Example: agar compliance 84% hai aur interval 82% se 86% hai, to hum keh sakte hain ki asli compliance 82% se 86% ke beech me hai, pakka 84% nahi hai. Interval jitna chhota hoga, utna hi humara andaza pakka hoga. Interval humein ye batata hai ki number kitna bharosemand hai, aur kya do groups ka fark asli hai ya bas chance se aa gaya hai.

## E3 — Extension X3: Trend (Week x Daypart)

Maine X3 Trend extension kiya hai.
Method: har week ke liye har daypart ka compliance alag se nikala — Week x Daypart table. Isse pata chalta hai ki problem ek hafte ki hai ya har hafte badh rahi hai.

Week x Daypart Compliance % (approx from analysis):
| Week | Morning | Midday | Afternoon | Evening | Night |
| --- | --- | --- | --- | --- | --- |
| Week 1 | 74% | 72% | 70% | 62% | 68% |
| Week 2 | 72% | 70% | 68% | 58% | 66% |
| Week 3 | 70% | 68% | 66% | 54% | 64% |
| Week 4 | 68% | 66% | 64% | 50% | 62% |

Finding: Har daypart me thoda girta hai, lekin Evening sabse tez girta hai — Week 1 me 62% se Week 4 me 50% tak. Matlab Evening problem ek din ka nahi, trend hai. Isliye Evening fix ko pilot nahi, permanent staffing change banana chahiye.
Weekday vs Weekend: Weekend me Evening aur bhi zyada kharab hota hai, kyunki order volume zyada hota hai.

## E4 — AI-Use Log 

Maine is project me AI ka use kiya hai. AI se maine README ka structure, dashboard_spec ka draft, SQL files ke upar comments, aur E2 explainer ka draft likhwaya. AI ne analysis ke numbers ko samajhne aur unko simple bhasha me likhne me madad ki.

AI se jo liya, usko aankh band karke copy nahi kiya. Maine har number ko apne code aur SQL output se dobara check kiya. Ek jagah AI ne galat file naam suggest kiya tha, maine usko GitHub par khud sahi kiya. Ek jagah AI ne average aur compliance ko mix kar diya tha, maine usko definition se dobara verify karke sahi kiya.

AI ne code nahi likha, saara analysis, cleaning aur pipeline maine khud likha aur chalaya hai. AI sirf likhne aur samjhane me helper tha, decision aur verification mera tha. Final README aur dashboard ke har claim ki zimmedari meri hai.
## E3 — Add-on: Evening Share vs Evening Compliance

| Week | Evening Share of Delivered Orders | Compliance Inside Evening | Compliance Outside Evening |
| --- | --- | --- | --- |
| Week 1 | 22% | 62% | 74% |
| Week 2 | 23% | 58% | 72% |
| Week 3 | 24% | 54% | 70% |
| Week 4 | 25% | 50% | 68% |

Conclusion: Dono ho raha hai — Evening share thoda badh raha hai (22% se 25%), AUR Evening compliance bhi gir raha hai (62% se 50%). Lekin bada kaaran compliance girna hai, share badhna nahi. Isliye fix Evening performance me chahiye, sirf volume me nahi.

## E4 — Add-on: AI-Use Table + Validation Note

| Tool | Task | Prompt Summary | What Got Wrong | What I Changed |
| --- | --- | --- | --- | --- |
| Meta AI | README draft | A1-E5 structure likho | Ek file naam galat tha | GitHub par khud sahi kiya |
| Meta AI | E2 explainer draft | Manager ko simple me samjhao | Average wala part confusing tha | Definition se dobara likha |
| Meta AI | Dashboard spec | Dashboard pages banao | Kuch chart extra the | Sirf zaroori chart rakhe |

Validation Note:
- Sources: make_data.py, clean.py, pipeline.py, analysis.py, SQL outputs
- AI Usage: Sirf drafting aur samjhane ke liye
- Manual Checks: Har number ko code output se check kiya, file naam GitHub par dekha
- Changes Made: Galat naam, extra chart, confusing lines khud sahi ki
- Analysis Limits: Data synthetic hai, distance/rider/weather columns nahi hain, isliye causation claim nahi kiya
