# QuickX 10-Minute SLA Analysis

## Run
python make_data.py
python clean.py
python analysis.py
python pipeline.py

## A1. Reconciliation
Raw rows: 20702 | Duplicates removed: 240 | Test records removed: 30
Rows after cleaning: 20432 | Cancelled: 660 | Delivered: 19772

## A2. Baseline
Overall compliance (<=10): 84.26% | (<10): 83.38% | Exactly 10.0: 173 orders
Publish <=10, kyunki brief me promise delivery_minutes <= 10 hai.

## A3. By city / week
Bengaluru: 84.92% (9825) | Mumbai: 83.60% (9947)
Week 1: 86.51% | Week 2: 85.52% | Week 3: 83.73% | Week 4: 81.26%

## A4. Stakeholders
Director: high interest, high influence - Manage closely
City heads: high/high - Manage closely
Store managers: high interest, low influence - Keep informed
Finance: low interest, high influence - Keep satisfied
Data team: low/low - Monitor
Ask/Need/Build: Director needs the weekly bottleneck table so that Evening staffing can be fixed.
Need sentence: Director needs to review the Evening plan every Monday so that compliance stops falling.

## B1. Day-part
Morning 92.19% | Midday 92.62% | Afternoon 92.83% | Evening 70.26% | Night 92.89%
Evening baaki sab se bahut kharab hai, baaki chaaron lagbhag ek jaise hain.

## B2. Cluster (DENSE_RANK, worst = 1)
Bengaluru: Whitefield 74.46% (1), Koramangala 88.31% (2), Indiranagar 88.50% (3), HSR Layout 88.53% (4)
Mumbai: Bandra 83.43% (1), Andheri West 83.62% (2), Powai 83.66% (3), Lower Parel 83.72% (4)
Whitefield sabse alag hai. Mumbai ranks meaningful nahi hain, chaaron 83.43%-83.72% ke andar hain.

## B3. Category
Grocery 85.56% | Dairy 85.95% | Snacks 86.06% | Personal Care 84.82% | Ice Cream 83.07% | Fruits & Vegetables 80.07%
F&V weakness survive karti hai: Mumbai me 74.34% vs Bengaluru 85.99%, Evening me 61.35% vs non-Evening 88.77%.
Ice Cream weakness survive nahi karti: non-Evening me 93.67% hai, sirf Evening me 72.34% girti hai.

## B4. Top 3 bottleneck (excess late)
1. Evening - 7387 orders, 70.26%, excess +1034.0 - Hypothesis: Evening me volume + prep load dono badhte hain.
2. Whitefield - 2478 orders, 74.46%, excess +242.9 - Hypothesis: Whitefield ki distance zyada hai.
3. Mumbai x Fruits & Vegetables - 1968 orders, 74.34%, excess +195.1 - Hypothesis: Mumbai me F&V ki extra prep late karti hai.

## B5. Evidence check (95% CI)
Evening vs others: +2.08 (2.00 to 2.15) - real gap
Whitefield vs others: +1.34 (1.23 to 1.45) - real gap
Mumbai F&V vs other Mumbai categories: lagbhag +1.20 (1.02 to 1.38) - real gap
Ice Cream vs Grocery, all: +0.23 (0.10 to 0.36) - chhota par real
Ice Cream vs Grocery, non-Evening: -0.11 (-0.25 to 0.02) - zero included, koi real gap nahi

## D1. First-read prompt (174 words)
Task: Give a first read of orders_raw.csv for 10-minute SLA compliance.
Context: Columns: order_id (text), customer_id (text), store_id (text), city (text), order_ts (text datetime), category (text), items (int), order_value_inr (int), distance_km (float), delivery_minutes (float, blank if cancelled), status (text: delivered / cancelled). On-time rule: delivered and delivery_minutes <= 10.
Constraints: Use only the listed columns. Compute everything with code, do not guess. List assumptions instead of guessing. Say when a number cannot be computed. Do not use any column that is not listed. Do not invent causes.
Format: Return (1) rows, columns, date range; (2) column profile; (3) quality issues; (4) three headline numbers with the code used; (5) questions for the data owner. Keep it under 300 words, tables only.

## D2. Audit - 8 errors
1. "20,702 orders" - 20,702 rows hain, 20,432 real orders (240 dup + 30 test hatane ke baad)
2. "Mumbai delivered 3,380" - sahi: 9,947
3. "Satisfaction 4.2/5" - aisa column hi nahi hai
4. "Mean 7.7 min, promise met for almost every order" - mean 7.68 hai par compliance sirf 84.26% hai, 3,113 orders late hain
5. "Fastest 1.0 min record" - 1.0 min test row hai, real fastest 2.6 min hai
6. "86.5% se 81.3%, 12-point drop" - 86.51% se 81.26% = 5.25-point drop
7. "Rider shortage cause hai" - rider column hi nahi hai, cause unknown hai
8. "Delays everywhere, worst cluster band karo" - delays concentrated hain, Whitefield ke bhi 1,845 orders on-time hain, close karna supported nahi hai

## E1. Decision memo
Decision: 2-week Evening pilot approve karo, Whitefield me ek extra rider slot add karo, Mumbai F&V prep ko Evening me alag queue do.
Evidence: Evening 70.26% vs others 92%+ | Whitefield 74.46% vs next-lowest 83.43% | Mumbai F&V 74.34% vs other Mumbai categories 84.69%-87.41% | Ice Cream non-Evening gap zero include karta hai, isliye category fix nahi hai.
Success: Evening 80%+, Whitefield 82%+, Mumbai F&V 82%+. Review har Monday. Limitations: rider/weather/staffing/satisfaction columns nahi hain, isliye cause unknown hai.

## E2. Explainer (manager ke liye)
84% compliance = har 100 me se 84 orders 10 min ke andar, 16 late.
Average achha hona promise ka jawab nahi deta: aadhe 4 min + aadhe 12 min = average 8 min, par aadhe customers ko promise toota.
95% interval = gap ko dobara naapne par lagbhag 95 baar me se 95 baar asli gap isi range me hoga. Evening gap +2.08 (2.00-2.15) me zero nahi hai, isliye gap real hai.

## E3. Extension X3 - trend
Week 1: Evening share 35.09%, Evening compliance 75.81%, non-Evening 92.29%, overall 86.51%
Week 2: 36.01%, 72.17%, 93.04%, 85.52%
Week 3: 37.75%, 69.03%, 92.64%, 83.73%
Week 4: 40.60%, 64.91%, 92.44%, 81.26%
Conclusion: dono se - Evening share badha AUR Evening compliance giri. Non-Evening stable raha.

## E4. AI-use log
Tool: Meta AI. Use: first drafts, SQL check, CI formula check. Verification: har number SQL/pandas run se milaya. Koi AI number bina verify kiye nahi daala.
Validation: Sources - orders_raw.csv, dark_stores.csv, orders_clean.csv. Manual checks - A1, A3, B1, B2, B5, X3 SQL + pandas me match. Changes - test rows, duplicates, invented causes, Ice Cream claim hataya. Limits - rider/weather/staffing/satisfaction columns nahi hain, results sirf is file/period ke liye hain.
