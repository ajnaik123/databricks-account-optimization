# Databricks Account Optimization Skill

A Claude Code skill that runs a comprehensive Databricks account optimization analysis — pulls consumption, SQL warehouses, managed tables, and jobs data from Logfood + Salesforce, identifies savings opportunities, validates against known pitfalls, and generates a Phase 1 report with one-pager and slide deck.

Built from validated work on the Campbell Soup Company engagement (April 2026), where it identified $375K-$650K in annualized savings and caught a 380x Predictive Optimization cost misattribution.

## Installation

### Option 1: Claude Code Skill (Recommended)

Copy the project to your Claude Code commands directory:

```bash
cp -r ~/code/databricks-account-optimization ~/.claude/commands/databricks-account-optimization
```

Then invoke with: `/databricks-account-optimization`

### Option 2: Run from repo

Navigate to the repo and tell Claude to follow SKILL.md:

```bash
cd ~/code/databricks-account-optimization
# Then in Claude Code: "Run the optimization analysis following SKILL.md for [Customer Name]"
```

## Prerequisites

- **Logfood access:** Connection to `central-logfood-prodtools-azure-westus` workspace (via Databricks MCP or CLI)
- **Salesforce access:** SF CLI authenticated or `salesforce-actions` skill configured
- **Glean access:** Optional but recommended for internal knowledge search

## Usage

```
/databricks-account-optimization
```

When prompted, provide:
- **Customer name** (required)
- **Platform Account ID** (optional — looked up automatically)
- **Architecture docs** (optional — PDFs or Google Docs)

The skill runs an 8-step workflow:
1. Input & prerequisites check
2. Salesforce lookup (account, UCOs, contacts, renewal)
3. Consumption analysis (SKU, trend, workspace, features)
4. SQL warehouse audit (inventory, sizing, idle time)
5. Managed table analysis (external vs managed, PO, VACUUM)
6. Classic jobs analysis (classic vs serverless, per-job TCO)
7. Architecture docs review (optional)
8. Analysis & output generation (validation, savings, report + one-pager + slides)

## Outputs

- `~/{Customer}/Phase1_Optimization_Report.md` — Full Phase 1 report
- `~/{Customer}/generated-slides/*_onepager.html` — Printable one-pager (11x8.5in)
- `~/{Customer}/generated-slides/*_deck.html` — Slide deck
- `~/{Customer}/Savings_Validation_Report.md` — Validation report (if corrections needed)

## Project Structure

```
databricks-account-optimization/
├── SKILL.md                              # Main orchestration (8-step workflow)
├── resources/
│   ├── LOGFOOD_QUERIES.sql              # Parameterized SQL queries for Logfood
│   ├── VALIDATION_CHECKS.md             # 8 rules that prevent data errors
│   ├── REPORT_TEMPLATE.md              # Phase 1 report skeleton
│   ├── ONEPAGER_TEMPLATE.html           # HTML one-pager with Databricks branding
│   └── SLIDES_SPEC.md                   # 10-slide deck specification
└── README.md                            # This file
```

## Validation Rules

The skill includes 8 validation rules learned from real engagements:

1. **Serverless SQL bills idle time** — autostop matters more than sizing
2. **PredOpt shares a billing SKU** — must filter by `product_type` (prevents 380x overcount)
3. **"Serverless GC" = General Compute** — not garbage collection, don't double-count
4. **Storage costs are usually negligible** — frame as compute savings instead
5. **Classic TCO requires VM costs** — DBU-only comparisons understate savings
6. **Photon is default on serverless** — don't recommend enabling what's already on
7. **ForEach orchestrators mask classic compute** — check task-level compute type
8. **Savings buckets interact** — apply overlap adjustment, present as ranges
