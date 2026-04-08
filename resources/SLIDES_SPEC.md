# Slides Specification — Account Optimization Deck

Generate a 10-slide Google Slides presentation using the `/google-slides` skill. Use the Databricks template (dark theme with red accent bar).

---

## Slide 1: Title Slide (Dark)

- **Title:** `{{CUSTOMER_NAME}} — Databricks Platform Optimization`
- **Subtitle:** `Phase 1: Discovery & Planning | {{DATE}}`
- **Footer:** `Prepared by {{AUTHOR_NAME}}, {{AUTHOR_TITLE}} | Confidential`

## Slide 2: Executive Summary (Light)

- **Title:** `Executive Summary`
- **Content:**
  - 12-month spend: {{TWELVE_MONTH_SPEND}} / Current run rate: {{RUN_RATE}}
  - Serverless adoption: {{SERVERLESS_PCT}}% | Active workspaces: {{WORKSPACE_COUNT}}
  - Production UCOs: {{UCO_COUNT}} live
  - **Savings opportunity: {{SAVINGS_RANGE}}/year**
- **Key message:** "Not shrinking the footprint — maximizing value per dollar spent"

## Slide 3: Consumption Overview (Light)

- **Title:** `Consumption Analysis`
- **Content:** Two columns:
  - Left: SKU breakdown pie/bar chart (top 5 SKUs with percentages)
  - Right: Monthly trend line chart (12 months)
- **Callout box:** Top 3 cost drivers with percentages

## Slide 4: Key Findings — What's Working (Dark)

- **Title:** `What's Working`
- **Content:** 5-7 bullet points of strengths with checkmarks
  - Serverless adoption, UC coverage, query health, growth trajectory, etc.
- **Key message:** "Strong foundation — opportunity is to optimize, not rebuild"

## Slide 5: Optimization #1 — Highest Priority (Light)

- **Title:** `{{OPT_1_TITLE}}`
- **Priority badge:** P0
- **Content:**
  - Current state (2-3 sentences with specific numbers)
  - Savings: {{OPT_1_SAVINGS}}/year
  - 3 specific actions
- **Supporting data:** Mini-table if applicable (e.g., warehouse inventory, top jobs)

## Slide 6: Optimization #2 — Second Priority (Light)

- **Title:** `{{OPT_2_TITLE}}`
- **Priority badge:** P0
- **Content:**
  - Current state with specific numbers
  - Savings: {{OPT_2_SAVINGS}}/year
  - 3 specific actions
- **Supporting data:** Mini-table if applicable

## Slide 7: Optimization #3 — Medium Priority (Light)

- **Title:** `{{OPT_3_TITLE}}`
- **Priority badge:** P1
- **Content:**
  - Current state with specific numbers
  - Savings/impact: {{OPT_3_SAVINGS}}
  - 3 specific actions

## Slide 8: Feature Adoption Opportunities (Dark)

- **Title:** `Platform Modernization`
- **Content:** 2-column grid of features:
  - Each feature: icon/name, what it replaces, value prop (1 line)
  - Typical features: Lakeflow Connect, DLT, Workflows, UC Row Filters, AI/BI + Genie, MLflow + FMAPIs
- **Key message:** "{{N}}+ features to adopt — reduce maintenance, improve reliability"

## Slide 9: Phased Timeline (Light)

- **Title:** `Phased Implementation Plan`
- **Content:** Horizontal timeline bar (same as one-pager):
  - Phase 2: Quick Wins (Month 1) — red
  - Phase 3: Pipeline Optimization (Months 2-3) — orange
  - Phase 4: Architecture Modernization (Months 3-5) — blue
  - Phase 5: Value Documentation (Ongoing) — green
- **Milestones:** 3-4 key dates with deliverables

## Slide 10: Impact Summary & Next Steps (Dark)

- **Title:** `Impact Summary`
- **Content:**
  - Savings table: Bucket | Range | Confidence | Timeline
  - **Total: {{SAVINGS_RANGE}}/year**
- **Next Steps:** 3-5 bullets
  - Workspace access, team introductions, Phase 2 kickoff, etc.
- **Footer:** Contact info

---

## Style Notes

- Use Databricks brand colors: Red (#FF3621), Dark (#1B3139), Navy (#003159)
- Red accent bar at bottom of every slide
- Inter font family (or fallback to system sans-serif)
- Dark slides for title, highlights, and closing; Light slides for data-heavy content
- Keep text concise — use the report for details, slides are for storytelling
- Every number should be specific (not "significant savings" — say "$90K-$150K/year")
- Include mini-tables for warehouse inventory and top jobs where applicable
