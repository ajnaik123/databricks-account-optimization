# {{CUSTOMER_NAME}} — Databricks Platform Optimization & Modernization Report

**Phase 1: Discovery & Planning**
**Prepared by:** {{AUTHOR_NAME}}, {{AUTHOR_TITLE}} (Databricks)
**Date:** {{DATE}}
**Account:** {{CUSTOMER_NAME}} ({{SALESFORCE_ACCOUNT_ID}})
**Cloud:** {{CLOUD_PROVIDER}} | Region: {{REGION}}
**Renewal:** {{RENEWAL_AMOUNT}} | {{RENEWAL_DATE}}

---

## Executive Summary

{{EXECUTIVE_SUMMARY}}

<!-- 2-3 paragraphs: environment growth trajectory, architectural maturity assessment,
     and dual approach (Optimize + Modernize + Expand). End with the business framing:
     "not to shrink the footprint but to maximize value per dollar spent." -->

**Current State:**

- **12-month spend:** {{TWELVE_MONTH_SPEND_DISCOUNTED}} (discounted) / {{TWELVE_MONTH_SPEND_LIST}} (list)
- **Current run rate:** ~{{MONTHLY_RUN_RATE}}/month (~{{ANNUALIZED_RUN_RATE}} annualized)
- **Active workspaces:** {{WORKSPACE_COUNT}} ({{WORKSPACE_DETAIL}})
- **Production UCOs:** {{UCO_COUNT}} live, {{UCO_PIPELINE}} in active pipeline
- **Serverless adoption:** {{SERVERLESS_PCT}}% of core compute
- **Effective discount:** {{DISCOUNT_PCT}}%

**Platform Maturity Snapshot:**

| Capability | Current State | Opportunity |
|------------|--------------|-------------|
| Compute | {{COMPUTE_STATE}} | {{COMPUTE_OPPORTUNITY}} |
| Table Management | {{TABLE_MGMT_STATE}} | {{TABLE_MGMT_OPPORTUNITY}} |
| Table Maintenance | {{TABLE_MAINT_STATE}} | {{TABLE_MAINT_OPPORTUNITY}} |
| Ingestion | {{INGESTION_STATE}} | {{INGESTION_OPPORTUNITY}} |
| Processing | {{PROCESSING_STATE}} | {{PROCESSING_OPPORTUNITY}} |
| Orchestration | {{ORCH_STATE}} | {{ORCH_OPPORTUNITY}} |
| Security | {{SECURITY_STATE}} | {{SECURITY_OPPORTUNITY}} |
| Governance | {{GOVERNANCE_STATE}} | {{GOVERNANCE_OPPORTUNITY}} |
| AI/ML | {{AIML_STATE}} | {{AIML_OPPORTUNITY}} |
| Analytics | {{ANALYTICS_STATE}} | {{ANALYTICS_OPPORTUNITY}} |

---

## 1. Usage Pattern Analysis

### 1.1 Consumption by SKU (Last 12 Months)

<!-- Insert table from Query 3A -->

| SKU | Total DBUs | Discounted Spend | % of Total |
|-----|-----------|-----------------|------------|
| {{SKU_ROWS}} |

**Top 3 cost drivers:** {{TOP_3_SUMMARY}}

### 1.2 Monthly Trend

<!-- Insert table from Query 3B -->

| Month | Discounted Spend | MoM Growth |
|-------|-----------------|------------|
| {{MONTHLY_ROWS}} |

{{TREND_NARRATIVE}}

### 1.3 Workspace Breakdown (Last 6 Months)

<!-- Insert table from Query 3C -->

| Workspace | Role | 6-Month Spend | % of Total |
|-----------|------|--------------|------------|
| {{WORKSPACE_ROWS}} |

> {{WORKSPACE_CRITICAL_FINDING}}

### 1.4 Day-of-Week Pattern

<!-- Insert table from Query 3E -->

| Period | Avg Daily Spend |
|--------|----------------|
| Weekday (Mon-Fri) | {{WEEKDAY_SPEND}} |
| Weekend (Sat-Sun) | {{WEEKEND_SPEND}} |

{{WEEKEND_ANALYSIS}}

### 1.5 Feature Adoption

<!-- Insert table from Query 3G + manual assessment -->

| Feature | Status | Notes |
|---------|--------|-------|
| {{FEATURE_ROWS}} |

### 1.6 Managed Tables Deep Dive

<!-- If applicable: table inventory, storage stats, PO coverage, maintenance coverage,
     UC revenue penetration, managed table creation momentum, what external tables miss -->

#### Table Inventory

| Table Type | Format | Count | % of Total |
|-----------|--------|-------|------------|
| {{TABLE_INVENTORY_ROWS}} |

#### Storage (Managed Tables Only)

| Metric | Value |
|--------|-------|
| Total managed table storage | {{MANAGED_STORAGE_TOTAL}} |
| Tables with size data | {{TABLES_WITH_SIZE}} |
| Largest single table | {{LARGEST_TABLE}} |
| Top 3 tables combined | {{TOP_3_TABLES_STORAGE}} |

#### Table Maintenance Coverage

| Maintenance Feature | Coverage | Gap |
|--------------------|----------|-----|
| Predictive Optimization | {{PO_COVERAGE}} | {{PO_GAP}} |
| VACUUM | {{VACUUM_COVERAGE}} | {{VACUUM_GAP}} |
| Liquid Clustering | {{CLUSTERING_COVERAGE}} | {{CLUSTERING_GAP}} |

### 1.7 SQL Warehouse Deep Dive

<!-- Insert tables from Queries 4A-4D -->

#### Warehouse Inventory

| WS | Endpoint ID | Size | Workers | Auto-Stop | Status | Queries/28d | P50 Latency | Cache Hit % |
|----|------------|------|---------|-----------|--------|------------|-------------|-------------|
| {{WAREHOUSE_ROWS}} |

{{WAREHOUSE_FINDINGS}}

#### SQL Cost by Workspace (T91d)

| Workspace | SQL Spend (T91d) | Queries (T91d) | Cost/Query | Endpoints |
|-----------|-----------------|---------------|------------|-----------|
| {{SQL_COST_ROWS}} |

{{SQL_COST_FINDINGS}}

### 1.8 Classic Jobs TCO Analysis

<!-- Insert tables from Queries 6A-6C + account team per-job TCO if available -->

#### Top Classic Jobs

| Job ID | T3M Runs | T3M Hours | Classic TCO | Serverless TCO | T3M Savings | Annual Savings |
|--------|----------|-----------|------------|---------------|------------|---------------|
| {{JOBS_ROWS}} |

{{JOBS_FINDINGS}}

---

## 2. Architecture Review — Optimization Opportunities

<!-- Each finding follows this format:
     ### 2.N [SEVERITY]: Finding Title
     > Source: [reference]
     **Current State:** what's happening
     **Impact:** why it matters (cost, performance, risk)
     **Recommendation:** what to do
     **Estimated Savings:** if quantifiable
-->

{{ARCHITECTURE_FINDINGS}}

<!-- Typical categories (include those relevant to the customer):
     - CRITICAL: Brute-force change detection, full-snapshot ingestion, full-overwrite patterns
     - HIGH: DEV exceeding PRD spend, classic jobs, triple-hop orchestration, SHA2 surrogate keys,
             low Photon adoption, secured schema duplication, custom ingestion frameworks,
             external tables missing auto-optimization, SQL warehouse autostop/sizing
     - MEDIUM: RLS via custom views, unnecessary storage hops, dormant workspaces
-->

---

## 3. Feature Adoption Opportunities

<!-- For each relevant Databricks feature not yet adopted, include:
     ### 3.N Feature Name — Short Description
     **What it replaces:** current approach
     **Value:** why switch
     **Effort:** rough estimate
     **Status:** GA/Preview
-->

{{FEATURE_OPPORTUNITIES}}

<!-- Typical features to evaluate:
     - Lakeflow Connect (managed ingestion)
     - Lakeflow Declarative Pipelines / DLT (managed ETL)
     - Predictive Optimization (auto table maintenance)
     - UC Row Filters / Column Masks (native security)
     - Databricks Workflows (native orchestration)
     - AI/BI Dashboards + Genie (self-service analytics)
     - Delta CDF (change propagation)
     - MLflow + Foundation Model APIs (AI/ML platform)
     - Managed Tables migration
-->

---

## 4. Impact Summary

| Bucket | Estimated Savings | Confidence | Timeline |
|--------|------------------|------------|----------|
| {{SAVINGS_ROWS}} |
| **Total** | **{{TOTAL_SAVINGS_RANGE}}** | | |

**Recommended customer-facing number: {{DEFENSIBLE_SAVINGS_RANGE}}**

---

## 5. Clarifying Questions

<!-- Questions that need customer answers before Phase 2 execution.
     Group by topic: Workspace Access, Pipeline Architecture, Cost Data, etc. -->

{{CLARIFYING_QUESTIONS}}

---

## 6. Optimization & Modernization Plan — Phased Approach

### Phase 2: Quick Wins (Weeks 1-3)

| # | Type | Action | Finding | Feature | Owner | Deliverable |
|---|------|--------|---------|---------|-------|-------------|
| {{PHASE_2_ROWS}} |

### Phase 3: Pipeline Optimization (Weeks 4-8)

| # | Type | Action | Finding | Feature | Owner | Deliverable |
|---|------|--------|---------|---------|-------|-------------|
| {{PHASE_3_ROWS}} |

### Phase 4: Architecture Modernization (Weeks 9-16)

| # | Type | Action | Finding | Feature | Owner | Deliverable |
|---|------|--------|---------|---------|-------|-------------|
| {{PHASE_4_ROWS}} |

### Phase 5: Value Documentation & Renewal Prep (Ongoing)

| # | Type | Action | Owner | Deliverable |
|---|------|--------|-------|-------------|
| {{PHASE_5_ROWS}} |

---

## 7. Timeline to Renewal

```
{{TIMELINE_ASCII}}
```

**Milestones:**

{{MILESTONES}}

---

## Appendix A: Source Documents & References

{{SOURCE_DOCS}}

## Appendix B: Reference Presentations (Databricks Internal)

| # | Title | Owner | Link |
|---|-------|-------|------|
| {{REFERENCE_DECKS}} |

## Appendix C: Key Contacts

| Name | Role | Organization | Focus |
|------|------|-------------|-------|
| {{CONTACTS_ROWS}} |
