---
name: databricks-account-optimization
description: Run a comprehensive Databricks account optimization analysis — pulls consumption, SQL warehouses, managed tables, jobs data from Logfood + Salesforce, identifies savings opportunities, and generates a Phase 1 report with one-pager and slide deck.
user-invocable: true
---

# Databricks Account Optimization Analysis

You are running a comprehensive Databricks account optimization analysis. This is a structured 8-step workflow that pulls data from multiple internal sources, validates findings against known pitfalls, and produces a customer-ready Phase 1 report with one-pager and slide deck.

**Resources directory:** `~/code/databricks-account-optimization/resources/`

---

## STEP 1: Input & Prerequisites

### Collect Information

Ask the user for:
- **Customer name** (required)
- **Platform Account ID** (optional — will look up from Salesforce/Logfood if not provided)
- **Cloud provider** (AWS / Azure / GCP — will determine from Logfood if not provided)
- **Architecture docs** (optional — PDF, Google Doc, or local file paths)
- **Account team docs** (optional — Google Slides/Docs with prior analysis)
- **Specific concerns** (optional — what the account team or customer wants to focus on)

### Verify Prerequisites

Before proceeding, confirm:
1. **Logfood access:** Use the `logfood-querier` skill or connect to `central-logfood-prodtools-azure-westus` workspace via Databricks MCP
2. **Salesforce access:** Use the `salesforce-actions` skill or SF CLI
3. **Glean access:** For internal knowledge search (optional but recommended)

If Logfood is not accessible, stop and help the user authenticate first using `/databricks-authentication`.

---

## STEP 2: Salesforce Lookup

Use the `salesforce-actions` skill or SF CLI to pull:

### Account Data
- Account name, ID, cloud, region
- Current ARR / commitment amount
- Renewal date and amount
- Account team (AE, SA, CSM)
- Escalation history (open/closed)
- Support case history

### Use Case Objects (UCOs)
- Total UCOs by stage (U1-U6)
- Production UCOs (U6) — count and descriptions
- Pipeline UCOs (U3-U5) — what's coming

### Contacts
- Key technical contacts (data engineering leads, architects)
- Executive sponsors
- Day-to-day POCs

### Record these values for later:
- `{customer_name}` — for report headers
- `{salesforce_account_id}` — for references
- `{renewal_date}` and `{renewal_amount}` — for timeline planning
- `{cloud_provider}` — for TCO calculations (VM costs differ by cloud)
- `{platform_account_id}` — for Logfood queries (get from Logfood if not in SF)

---

## STEP 3: Consumption Analysis

Run the following queries from `resources/LOGFOOD_QUERIES.sql`, substituting `{platform_account_id}`:

### Execute in order:
1. **Query 3A** — SKU breakdown (12 months)
2. **Query 3B** — Monthly trend
3. **Query 3C** — Workspace breakdown (6 months)
4. **Query 3D** — Product type breakdown (6 months) — **CRITICAL: uses `product_type` not just `sku_name`**
5. **Query 3E** — Day-of-week pattern
6. **Query 3F** — Serverless vs classic split
7. **Query 3G** — Feature adoption (non-core products)

### Validate (per `resources/VALIDATION_CHECKS.md`):

**Rule #2 check:** Look at Query 3D results. If Predictive Optimization appears as a top-5 cost driver (>5% of total), you likely have a SKU attribution error. Run the `PREDOPT` supplemental query to verify actual PredOpt cost by `product_type`.

**Rule #4 check:** Run the `STORAGE` supplemental query. If storage costs are <$1,000/year, note this — do NOT position storage reduction as a cost savings lever later.

**Rule #6 check:** If serverless adoption is >50% (Query 3F), note that Photon is already default on serverless. Adjust any Photon adoption narrative accordingly.

### Record key metrics:
- 12-month total spend (discounted and list)
- Current monthly run rate
- Top 3 SKUs by spend
- Serverless adoption %
- Workspace count and per-workspace spend
- DEV vs PRD spend ratio
- Weekend/weekday ratio
- Effective discount rate

---

## STEP 4: SQL Warehouse Audit

Run queries from `resources/LOGFOOD_QUERIES.sql`:

1. **Query 4A** — SQL warehouse inventory (sizes, autostop, query counts, latencies)
2. **Query 4B** — Query performance by source (PowerBI, notebooks, Genie, etc.)
3. **Query 4C** — SQL cost by workspace (T91d)
4. **Query 4D** — Weekend vs weekday SQL spend (idle time evidence)

### Validate:

**Rule #1 check:** Look at autostop values in Query 4A. If any warehouse has `auto_stop_mins >= 60`, calculate idle time cost:
- `weekend_ratio = weekend_avg / weekday_avg` (from Query 4D)
- If weekend_ratio > 0.5, warehouses are likely running 24/7
- Estimated idle fraction = 1 - (active_query_time / total_running_time)
- SQL idle savings = annual_sql_spend × idle_fraction × (1 - new_idle_fraction_with_5min_autostop)

**Rule #3 check:** If you see `sql_serverless_gc_dollars` in workspace_metrics, this is General Compute (same cost as SQL serverless, different metric). Do NOT add it on top of SQL spend.

### Assess:
- Which warehouses are oversized? (P50 latency < 1s on Large = oversized)
- Which workspaces have too many warehouses? (consolidation opportunity)
- What BI tools are connecting? (PowerBI, Genie, notebooks)
- Are any non-standard tools running expensive queries? (security scanners, ETL tools)

### Record:
- Total SQL spend (annual)
- Number of warehouses by workspace
- Autostop configuration across all warehouses
- Warehouse sizing recommendations
- SQL idle savings estimate (range)

---

## STEP 5: Managed Table Analysis

Run queries from `resources/LOGFOOD_QUERIES.sql`:

1. **Query 5A** — Table inventory (managed vs external counts)
2. **Query 5B** — Managed table storage stats
3. **Query 5C** — Top tables by size (VACUUM prioritization)
4. **Query 5D** — Predictive Optimization coverage
5. **Query 5E** — Table maintenance coverage (VACUUM, clustering)
6. **Query 5F** — Lakehouse maturity score
7. **Query 5G** — UC revenue and managed table penetration

### Assess:
- External:managed table ratio (>3:1 is a significant opportunity)
- VACUUM coverage on managed tables (especially large tables)
- Liquid clustering adoption
- PO enablement rate
- UC revenue penetration (target: >80%)
- Managed table creation trend (are new tables increasingly managed?)
- Which workloads/workspaces have lowest managed table adoption?

### Record:
- Total table count (managed, external, views)
- External:managed ratio
- VACUUM coverage %
- Top tables needing VACUUM (with sizes)
- Managed table revenue penetration %
- Table creation momentum trend

---

## STEP 6: Classic Jobs Analysis

Run queries from `resources/LOGFOOD_QUERIES.sql`:

1. **Query 6A** — Classic vs serverless jobs monthly trend
2. **Query 6B** — Classic jobs annual spend
3. **Query 6C** — Serverless migration progress (% over time)

### Validate:

**Rule #5 check:** If account team has per-job TCO data with VM costs, use it. If not, note that classic DBU costs understate true TCO by 30-60% (missing VM costs). Flag this as a data gap.

**Rule #7 check:** If per-job data is available, check for ForEach orchestrator pattern — where the orchestrator runs serverless but task compute is classic. These jobs appear more migrated than they are.

### Assess:
- Classic jobs annual spend
- Migration velocity (is serverless % increasing month over month?)
- Top 5 classic jobs by spend (if per-job data available)
- Per-job migration candidates vs skip candidates (cheap VM jobs)
- Total classic-to-serverless savings opportunity (including VM elimination)

### Record:
- Classic jobs annual spend
- Current serverless jobs %
- Migration trend direction
- Top job savings opportunities
- Jobs savings estimate (range)

---

## STEP 7: Architecture Docs Review (Optional)

If architecture documents were provided (PDFs, Google Docs):

### Read and analyze for:
1. **Ingestion patterns** — full snapshot vs CDC, staging hops, ADF/custom pipelines
2. **Processing patterns** — brute-force comparison, full-overwrite, custom frameworks
3. **Key design** — surrogate key implementation (SHA2 vs hash), SCD Type 2 approach
4. **Orchestration** — multi-hop (Stonebranch/Airflow → ADF → Databricks)
5. **Security model** — custom views, secured schemas, RLS implementation
6. **Data governance** — UC vs external catalog tools (data.world, Collibra)

### Use the `databricks-docs` skill to verify:
- Which Databricks features could replace custom implementations
- GA status of recommended features
- Best practices for migration approach

### Record architecture findings with:
- Severity (CRITICAL / HIGH / MEDIUM / LOW)
- Current state description
- Impact (cost, performance, maintenance)
- Recommended action
- Estimated savings or efficiency gain (if quantifiable)

---

## STEP 8: Analysis & Output Generation

### 8A: Apply Validation Checks

Review ALL findings against `resources/VALIDATION_CHECKS.md`:

- [ ] **Rule 1:** SQL idle time accounted for correctly
- [ ] **Rule 2:** PredOpt cost verified by `product_type` (not SKU total)
- [ ] **Rule 3:** "Serverless GC" not double-counted
- [ ] **Rule 4:** Storage costs checked — reframe as compute if negligible
- [ ] **Rule 5:** Classic jobs TCO includes VM costs (or flagged as gap)
- [ ] **Rule 6:** Photon narrative adjusted for serverless default
- [ ] **Rule 7:** ForEach orchestrator pattern checked
- [ ] **Rule 8:** Savings buckets checked for overlap

### 8B: Compute Savings Estimates

For each savings bucket, compute:
1. **Conservative estimate** (floor you'd stake credibility on)
2. **Optimistic estimate** (achievable with full execution)
3. **Confidence level** (High / Medium / Low)

Apply **Rule #8** overlap adjustment:
- If two buckets target the same spend pool, cap combined savings at 70% of that pool
- Apply 10-20% discount on total to account for interaction effects

**Recommended customer-facing number:** Use the validated range (conservative to optimistic after overlap adjustment).

### 8C: Generate Phase 1 Report

Use `resources/REPORT_TEMPLATE.md` as the skeleton. Fill in all `{{PLACEHOLDER}}` values from the data collected in Steps 2-7.

Write the report to: `~/{customer_name}/Phase1_Optimization_Report.md`

Key sections to ensure quality:
- Executive Summary must lead with the savings range and dual approach
- Platform Maturity table must be specific (not generic)
- Every finding must cite its data source
- Phased plan must have specific owners and deliverables
- Timeline must align with renewal date

### 8D: Generate One-Pager

Use `resources/ONEPAGER_TEMPLATE.html` as the template. Fill in all `{{PLACEHOLDER}}` values.

The one-pager must have:
- 5-6 cards (top 3-4 optimization areas + platform modernization + "what's working")
- Specific dollar savings on each card
- 3 action items per card
- Timeline bar at bottom
- Footer with 5 key metrics

Write to: `~/{customer_name}/generated-slides/{customer_name_slug}_optimization_onepager.html`

### 8E: Generate Slide Deck

Use `resources/SLIDES_SPEC.md` as the specification. Generate using the `/google-slides` skill if available, otherwise create an HTML slide deck.

Write to: `~/{customer_name}/generated-slides/{customer_name_slug}_optimization_deck.html`

### 8F: Generate Savings Validation Report (Optional)

If significant corrections were made (e.g., PredOpt overcounting, storage cost reframing), generate a separate validation report documenting:
- What was claimed vs what was verified
- Methodology used
- Data sources
- Corrected estimates

Write to: `~/{customer_name}/Savings_Validation_Report.md`

---

## Post-Completion

After generating all outputs:

1. **Summarize** to the user:
   - Customer name and cloud
   - Total savings range (validated)
   - Top 3 findings
   - Number of architecture recommendations
   - Links to generated files

2. **Update memory:** Add a project memory entry for the customer with:
   - Engagement context
   - Key contacts
   - Savings estimates
   - Phase status
   - Local file paths

3. **Suggest next steps:**
   - Get workspace access for Phase 2
   - Schedule team intro meeting
   - Share report with account team for review
   - Begin Phase 2 quick wins

---

## Error Handling

### If Logfood queries fail:
- Check workspace connectivity: `/databricks-config`
- Verify platform_account_id is correct
- Try alternative table names (some Logfood tables have been renamed)

### If Salesforce data is incomplete:
- Use Glean to search for account context
- Check Slack channels for account discussion
- Note gaps in the report and flag as "needs verification"

### If savings estimates seem too high:
- Re-run validation checks (especially Rules #2, #3, #8)
- Cross-reference with Logfood billing data
- Apply additional overlap discount
- Use the conservative end of the range for customer-facing materials

### If savings estimates seem too low:
- Check if VM costs are included in classic jobs TCO
- Verify SQL idle time is being captured (weekend/weekday ratio)
- Look for additional optimization vectors (dormant workspaces, dev controls)
