# Validation Checks — Account Optimization

These rules were validated through the Campbell Soup engagement (April 2026). They prevent data interpretation errors that can undermine credibility. Apply them during Step 8 (Analysis & Output Generation) and whenever reviewing intermediate results.

---

## Rule 1: Serverless SQL Bills Idle Time

**What:** Serverless SQL warehouses bill per-second in RUNNING state, **including idle time** between queries. A warehouse with 24-hour autostop that receives one query per hour still bills for 24 hours of compute.

**How to detect:** Compare weekend vs weekday SQL spend. If weekend spend is >50% of weekday, warehouses are likely running 24/7 due to high autostop values. Verify by checking `auto_stop_mins` in `eng_dbsql.clusters`.

**Common error:** Assuming SQL cost = query execution cost. The majority of SQL spend can be idle billing.

**Impact:** Autostop reduction (24h to 5-10 min) is typically the single largest SQL savings lever. Serverless cold start is ~15 seconds — nearly invisible to users.

---

## Rule 2: Predictive Optimization Shares a Billing SKU

**What:** Predictive Optimization uses the same billing SKU as serverless jobs (e.g., `PREMIUM_JOBS_SERVERLESS_COMPUTE_US_EAST`). It is distinguished **only** by the `product_type` field in `paid_usage_metering`.

**How to detect:** Always filter by `product_type = 'PREDICTIVE_OPTIMIZATION'` when calculating PredOpt costs. Never use SKU-level totals.

**Common error:** Attributing the entire `SERVERLESS_COMPUTE` SKU total to PredOpt. In the Campbell's case, this led to a **380x overcount** ($580K claimed vs $1,517 actual).

**Impact:** PredOpt is typically <0.5% of total spend. If your analysis shows PredOpt as a top-5 cost driver, you almost certainly have a SKU attribution error.

**Validation query:** Run the `PREDOPT` query in `LOGFOOD_QUERIES.sql` and verify PredOpt is a small fraction of the SKU.

---

## Rule 3: "Serverless GC" = General Compute, NOT Garbage Collection

**What:** In the `workspace_metrics` Logfood table, the field `sql_serverless_gc_dollars` refers to **General Compute** categorization, not Java garbage collection.

**How to detect:** Cross-reference against `paid_usage_metering` with the `PREMIUM_SERVERLESS_SQL_COMPUTE` SKU. The GC figure should approximately match the SQL serverless compute total — it's the same cost viewed through a different lens.

**Common error:** Treating "Serverless GC" as a separate, additional cost on top of SQL spend. This can double-count SQL costs.

**Impact:** Can inflate SQL optimization savings by 2x if double-counted.

---

## Rule 4: Storage Costs Are Usually Negligible

**What:** Managed table storage costs on Databricks are typically negligible relative to compute costs. In Campbell's case: $0.47/year total storage.

**How to detect:** Run the `STORAGE` query in `LOGFOOD_QUERIES.sql`. If storage is <1% of total spend, do not position storage reduction as a cost savings lever.

**Common error:** Claiming "60-80% storage reduction" as a significant dollar savings when storage is <$100/year. This damages credibility.

**Impact:** Reframe storage-related optimizations (CDC, managed tables) as **compute savings** — less data to ingest and process means fewer compute hours. The storage narrative should be about performance and governance, not cost.

---

## Rule 5: Serverless vs Classic TCO Requires VM Costs

**What:** Classic job clusters incur both DBU costs (billed by Databricks) AND cloud VM costs (billed by AWS/Azure/GCP). Serverless eliminates the VM cost entirely.

**How to detect:** Check if the account team or customer can provide Azure/AWS bills alongside DBU costs. Without VM costs, classic TCO is understated by 30-60%.

**Common error:** Comparing only DBU costs between classic and serverless. Classic DBU rates are lower, but total cost (DBU + VM) is often higher.

**Impact:** The true savings from serverless migration are larger than DBU-only comparisons suggest. However, some jobs use cheap VM types (e.g., F-series on Azure) where serverless can actually cost more — always do per-job TCO analysis for the top 5-10 jobs.

**Exception:** If a job uses cheap burstable/spot VMs, serverless may cost MORE. Flag these as "skip" candidates.

---

## Rule 6: Photon Is Default on All Serverless Compute

**What:** All serverless compute (SQL, jobs, interactive) runs Photon by default. Low Photon adoption in the SKU breakdown refers only to **classic** clusters.

**How to detect:** If serverless adoption is >50%, Photon adoption will appear low in SKU-level analysis because classic-Photon is a separate SKU. The actual Photon coverage is much higher than the SKU percentage suggests.

**Common error:** Reporting "6% Photon adoption" when 81% of compute is serverless (and therefore Photon-enabled). The real Photon coverage is ~81%.

**Impact:** Don't recommend "enable Photon" for workloads that are already on serverless — it's already on. Only recommend Photon for remaining classic clusters.

---

## Rule 7: ForEach Orchestrator Pattern Masks Classic Compute

**What:** Databricks Jobs with ForEach tasks can show the orchestrator running on serverless while 97%+ of the actual task compute runs on classic job clusters. This creates a false impression of serverless migration progress.

**How to detect:** Look at the account team's per-job TCO analysis. If a job has both serverless and classic costs, check whether the serverless cost is only the ForEach orchestrator (<5% of total job cost).

**Common error:** Reporting a job as "partially migrated to serverless" when only the orchestrator (not the task compute) uses serverless.

**Impact:** Classic jobs savings opportunities may be larger than they appear if ForEach orchestration is masking classic task execution.

---

## Rule 8: Savings Buckets Interact — Apply Overlap Adjustment

**What:** Optimization savings cannot be summed independently across all buckets. Some savings interact:
- SQL autostop reduction and warehouse consolidation overlap (consolidation reduces idle windows, but autostop reduction already eliminates most idle time)
- Silver Type 2 and Silver Type 1 optimizations both target the same processing layer — combined savings cannot exceed total Silver compute
- Pipeline optimizations reduce compute that may have been counted in the classic jobs migration bucket

**How to detect:** After computing individual bucket savings, check:
1. Do any two buckets target the same workload/spend pool?
2. Does the sum of savings exceed 70% of the spend pool they target?
3. Are upper-bound estimates assuming independent, non-overlapping effects?

**Common error:** Summing savings linearly. For Campbell's, naive summation gave $500K-$750K+ but validated total was $374K-$665K after overlap adjustment.

**Impact:** Always present a **range** (conservative to optimistic) and apply a 10-20% overlap discount on the total. The conservative end should be the number you'd stake your credibility on.

---

## Quick Reference: Validation Checklist

Before presenting any optimization analysis to a customer, verify:

- [ ] PredOpt cost filtered by `product_type`, not SKU total
- [ ] Storage costs checked — if <$100/yr, reframe as compute savings
- [ ] SQL warehouse autostop values confirmed (not assumed)
- [ ] Weekend/weekday ratio checked for idle time evidence
- [ ] "Serverless GC" not double-counted with SQL spend
- [ ] Classic jobs TCO includes VM costs (not just DBUs)
- [ ] ForEach jobs checked for orchestrator-only serverless
- [ ] Photon adoption adjusted for serverless default
- [ ] Savings buckets checked for overlap
- [ ] Total savings presented as a range with conservative floor
